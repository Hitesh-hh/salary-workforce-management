-- Corporate Workforce Management System (CWMS) - MySQL Version
-- Financial Management Stored Procedures

USE cwms_corporate_db;

DELIMITER //

-- =====================================================
-- PROCESS MONTHLY PAYROLL PROCEDURE
-- =====================================================
CREATE PROCEDURE process_monthly_payroll(
    IN p_payroll_period VARCHAR(20),
    IN p_processed_by_user VARCHAR(50)
)
BEGIN
    DECLARE v_payroll_id INT;
    DECLARE v_gross_earnings DECIMAL(10,2);
    DECLARE v_net_earnings DECIMAL(10,2);
    DECLARE v_tax_deduction_amount DECIMAL(8,2);
    DECLARE v_benefits_cost DECIMAL(8,2);
    DECLARE v_other_deductions DECIMAL(8,2);
    DECLARE v_total_processed INT DEFAULT 0;
    DECLARE v_total_gross DECIMAL(12,2) DEFAULT 0;
    DECLARE v_total_net DECIMAL(12,2) DEFAULT 0;
    DECLARE v_total_tax DECIMAL(10,2) DEFAULT 0;
    
    DECLARE done INT DEFAULT FALSE;
    DECLARE staff_cursor CURSOR FOR
        SELECT s.staff_id, s.given_name, s.family_name
        FROM STAFF_PROFILES s
        WHERE s.work_status = 'Active';
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Check if payroll already processed for this period
    IF EXISTS (SELECT 1 FROM PAYROLL_PROCESSING WHERE payroll_period = p_payroll_period AND processing_status = 'Processed') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payroll already processed for this period';
    END IF;
    
    OPEN staff_cursor;
    
    payroll_loop: LOOP
        FETCH staff_cursor INTO @staff_id, @given_name, @family_name;
        IF done THEN
            LEAVE payroll_loop;
        END IF;
        
        -- Generate payroll ID
        SELECT COALESCE(MAX(payroll_id), 800000) + 1 INTO v_payroll_id FROM PAYROLL_PROCESSING;
        
        -- Calculate earnings components
        SET v_gross_earnings = calculate_total_earnings(@staff_id, p_payroll_period);
        
        -- Calculate deductions
        SET v_tax_deduction_amount = calculate_tax_deduction(v_gross_earnings);
        SET v_benefits_cost = calculate_benefits_cost(@staff_id);
        SET v_other_deductions = v_tax_deduction_amount + v_benefits_cost;
        
        -- Calculate net earnings
        SET v_net_earnings = v_gross_earnings - v_other_deductions;
        
        -- Insert payroll processing record
        INSERT INTO PAYROLL_PROCESSING (
            payroll_id, staff_id, payroll_period, processing_date,
            gross_earnings, base_earnings, total_deductions, net_earnings,
            tax_deduction, health_insurance_deduction, processed_by_user, processing_timestamp,
            processing_status
        ) VALUES (
            v_payroll_id, @staff_id, p_payroll_period, CURDATE(),
            v_gross_earnings, v_gross_earnings, v_other_deductions, v_net_earnings,
            v_tax_deduction_amount, v_benefits_cost, p_processed_by_user, NOW(),
            'Processed'
        );
        
        -- Log the transaction
        INSERT INTO SYSTEM_AUDIT (
            table_name, operation_type, record_identifier, new_values, modified_by_user
        ) VALUES (
            'PAYROLL_PROCESSING',
            'INSERT',
            v_payroll_id,
            JSON_OBJECT(
                'staff_id', @staff_id,
                'staff_name', CONCAT(@given_name, ' ', @family_name),
                'payroll_period', p_payroll_period,
                'gross_earnings', v_gross_earnings,
                'net_earnings', v_net_earnings,
                'tax_deduction', v_tax_deduction_amount
            ),
            p_processed_by_user
        );
        
        -- Update totals
        SET v_total_processed = v_total_processed + 1;
        SET v_total_gross = v_total_gross + v_gross_earnings;
        SET v_total_net = v_total_net + v_net_earnings;
        SET v_total_tax = v_total_tax + v_tax_deduction_amount;
        
    END LOOP;
    
    CLOSE staff_cursor;
    
    COMMIT;
    
    -- Return summary
    SELECT 
        CONCAT('Monthly payroll processed successfully for period: ', p_payroll_period) AS message,
        v_total_processed AS total_staff_processed,
        v_total_gross AS total_gross_earnings,
        v_total_net AS total_net_earnings,
        v_total_tax AS total_tax_deductions;
        
END //

-- =====================================================
-- CALCULATE TOTAL EARNINGS FUNCTION
-- =====================================================
CREATE FUNCTION calculate_total_earnings(
    p_staff_id INT,
    p_payroll_period VARCHAR(20)
) 
RETURNS DECIMAL(10,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_base_compensation DECIMAL(10,2);
    DECLARE v_allowances DECIMAL(8,2);
    DECLARE v_bonus DECIMAL(8,2);
    DECLARE v_overtime DECIMAL(8,2);
    DECLARE v_total DECIMAL(10,2);
    
    -- Get base compensation and allowances
    SELECT 
        COALESCE(r.base_compensation, 0),
        COALESCE(r.accommodation_allowance, 0) + COALESCE(r.travel_allowance, 0) + 
        COALESCE(r.meal_allowance, 0) + COALESCE(r.special_allowance, 0) + 
        COALESCE(r.remote_work_allowance, 0)
    INTO v_base_compensation, v_allowances
    FROM REMUNERATION_STRUCTURE r
    WHERE r.staff_id = p_staff_id AND r.effective_to_date IS NULL;
    
    -- Get performance bonus based on latest assessment
    SELECT COALESCE(MAX(overall_score), 0) * 1200 INTO v_bonus
    FROM PERFORMANCE_ASSESSMENT
    WHERE staff_id = p_staff_id
    AND assessment_status = 'Completed'
    AND review_period = p_payroll_period;
    
    -- Calculate overtime (simplified calculation - 12% of base)
    SET v_overtime = v_base_compensation * 0.12;
    
    -- Calculate total
    SET v_total = v_base_compensation + v_allowances + v_bonus + v_overtime;
    
    RETURN v_total;
    
END //

-- =====================================================
-- PROCESS COMPENSATION ADJUSTMENT PROCEDURE
-- =====================================================
CREATE PROCEDURE process_compensation_adjustment(
    IN p_staff_id INT,
    IN p_adjustment_percentage DECIMAL(5,2),
    IN p_effective_date DATE,
    IN p_adjustment_reason TEXT,
    IN p_approved_by INT,
    IN p_modified_by_user VARCHAR(50)
)
BEGIN
    DECLARE v_old_compensation DECIMAL(10,2);
    DECLARE v_new_compensation DECIMAL(10,2);
    DECLARE v_remuneration_id INT;
    DECLARE v_old_values JSON;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Get current compensation
    SELECT 
        base_compensation,
        JSON_OBJECT(
            'base_compensation', base_compensation,
            'effective_from_date', effective_from_date,
            'last_modified', updated_at
        )
    INTO v_old_compensation, v_old_values
    FROM REMUNERATION_STRUCTURE
    WHERE staff_id = p_staff_id AND effective_to_date IS NULL;
    
    IF v_old_compensation IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Staff remuneration record not found';
    END IF;
    
    -- Calculate new compensation
    SET v_new_compensation = v_old_compensation * (1 + p_adjustment_percentage / 100);
    
    -- End current remuneration record
    UPDATE REMUNERATION_STRUCTURE
    SET effective_to_date = p_effective_date - INTERVAL 1 DAY
    WHERE staff_id = p_staff_id AND effective_to_date IS NULL;
    
    -- Create new remuneration record
    SELECT COALESCE(MAX(remuneration_id), 400000) + 1 INTO v_remuneration_id FROM REMUNERATION_STRUCTURE;
    
    INSERT INTO REMUNERATION_STRUCTURE (
        remuneration_id, staff_id, base_compensation, effective_from_date, 
        created_by_user, approval_status, approved_by, approval_date, approval_notes
    ) VALUES (
        v_remuneration_id, p_staff_id, v_new_compensation, p_effective_date, 
        p_modified_by_user, 'Approved', p_approved_by, CURDATE(), p_adjustment_reason
    );
    
    -- Log the adjustment
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier, previous_values, new_values, modified_by_user
    ) VALUES (
        'REMUNERATION_STRUCTURE',
        'UPDATE',
        p_staff_id,
        v_old_values,
        JSON_OBJECT(
            'base_compensation', v_new_compensation,
            'adjustment_percentage', p_adjustment_percentage,
            'effective_from_date', p_effective_date,
            'adjustment_reason', p_adjustment_reason,
            'approved_by', p_approved_by,
            'approval_date', CURDATE()
        ),
        p_modified_by_user
    );
    
    COMMIT;
    
    SELECT 
        CONCAT('Compensation adjustment processed successfully. New compensation: $', v_new_compensation) AS message,
        v_old_compensation AS old_compensation,
        v_new_compensation AS new_compensation,
        p_adjustment_percentage AS adjustment_percentage;
        
END //

-- =====================================================
-- ENROLL STAFF BENEFITS PROCEDURE
-- =====================================================
CREATE PROCEDURE enroll_staff_benefits(
    IN p_staff_id INT,
    IN p_benefit_id INT,
    IN p_dependent_count INT DEFAULT 0,
    IN p_enrollment_date DATE DEFAULT NULL,
    IN p_modified_by_user VARCHAR(50)
)
BEGIN
    DECLARE v_enrollment_id INT;
    DECLARE v_monthly_premium_amount DECIMAL(8,2);
    DECLARE v_benefit_name VARCHAR(50);
    DECLARE v_staff_name VARCHAR(100);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Set default enrollment date
    IF p_enrollment_date IS NULL THEN
        SET p_enrollment_date = CURDATE();
    END IF;
    
    -- Check if staff is active
    IF NOT EXISTS (SELECT 1 FROM STAFF_PROFILES WHERE staff_id = p_staff_id AND work_status = 'Active') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot enroll inactive staff member in benefits';
    END IF;
    
    -- Check if benefit is available
    IF NOT EXISTS (SELECT 1 FROM BENEFITS_CATALOG WHERE benefit_id = p_benefit_id AND is_available = TRUE) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Benefit package not available';
    END IF;
    
    -- Check if already enrolled
    IF EXISTS (SELECT 1 FROM CORPORATE_BENEFITS WHERE staff_id = p_staff_id AND benefit_id = p_benefit_id AND enrollment_status = 'Active') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Staff already enrolled in this benefit';
    END IF;
    
    -- Get benefit information
    SELECT benefit_name, (employee_share + employer_share) * (1 + p_dependent_count * 0.6)
    INTO v_benefit_name, v_monthly_premium_amount
    FROM BENEFITS_CATALOG
    WHERE benefit_id = p_benefit_id;
    
    -- Get staff name
    SELECT CONCAT(given_name, ' ', family_name) INTO v_staff_name
    FROM STAFF_PROFILES WHERE staff_id = p_staff_id;
    
    -- Generate enrollment ID
    SELECT COALESCE(MAX(enrollment_id), 900000) + 1 INTO v_enrollment_id FROM CORPORATE_BENEFITS;
    
    -- Insert enrollment
    INSERT INTO CORPORATE_BENEFITS (
        enrollment_id, staff_id, benefit_id, enrollment_date,
        coverage_start_date, dependent_count, monthly_premium_amount, enrollment_status
    ) VALUES (
        v_enrollment_id, p_staff_id, p_benefit_id, p_enrollment_date,
        p_enrollment_date, p_dependent_count, v_monthly_premium_amount, 'Active'
    );
    
    -- Log the enrollment
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier, new_values, modified_by_user
    ) VALUES (
        'CORPORATE_BENEFITS',
        'INSERT',
        v_enrollment_id,
        JSON_OBJECT(
            'staff_id', p_staff_id,
            'staff_name', v_staff_name,
            'benefit_id', p_benefit_id,
            'benefit_name', v_benefit_name,
            'dependent_count', p_dependent_count,
            'monthly_premium', v_monthly_premium_amount,
            'enrollment_date', p_enrollment_date
        ),
        p_modified_by_user
    );
    
    COMMIT;
    
    SELECT 
        CONCAT('Benefits enrollment completed successfully for ', v_staff_name) AS message,
        v_enrollment_id AS enrollment_id,
        v_benefit_name AS benefit_name,
        v_monthly_premium_amount AS monthly_premium;
        
END //

-- =====================================================
-- GENERATE PAYROLL REPORT PROCEDURE
-- =====================================================
CREATE PROCEDURE generate_payroll_report(
    IN p_payroll_period VARCHAR(20),
    IN p_division_id INT DEFAULT NULL
)
BEGIN
    SELECT 
        pp.payroll_id,
        pp.staff_id,
        CONCAT(sp.given_name, ' ', sp.family_name) as staff_name,
        sp.employee_number,
        d.division_name,
        pp.payroll_period,
        pp.processing_date,
        pp.gross_earnings,
        pp.base_earnings,
        pp.total_allowances,
        pp.total_deductions,
        pp.net_earnings,
        pp.bonus_amount,
        pp.overtime_earnings,
        pp.tax_deduction,
        pp.social_security_contribution,
        pp.health_insurance_deduction,
        pp.retirement_contribution,
        pp.other_deductions,
        pp.payment_method,
        pp.processing_status,
        pp.processed_by_user
    FROM PAYROLL_PROCESSING pp
    JOIN STAFF_PROFILES sp ON pp.staff_id = sp.staff_id
    LEFT JOIN DIVISION_INFO d ON sp.division_id = d.division_id
    WHERE pp.payroll_period = p_payroll_period
    AND (p_division_id IS NULL OR sp.division_id = p_division_id)
    ORDER BY sp.employee_number;
    
    -- Summary totals
    SELECT 
        COUNT(*) as total_staff,
        SUM(gross_earnings) as total_gross_earnings,
        SUM(net_earnings) as total_net_earnings,
        SUM(total_deductions) as total_deductions,
        SUM(tax_deduction) as total_tax_deductions,
        SUM(health_insurance_deduction) as total_health_insurance,
        SUM(retirement_contribution) as total_retirement_contributions
    FROM PAYROLL_PROCESSING pp
    JOIN STAFF_PROFILES sp ON pp.staff_id = sp.staff_id
    WHERE pp.payroll_period = p_payroll_period
    AND (p_division_id IS NULL OR sp.division_id = p_division_id);
    
END //

-- =====================================================
-- CALCULATE TAX DEDUCTION FUNCTION
-- =====================================================
CREATE FUNCTION calculate_tax_deduction(
    p_gross_earnings DECIMAL(10,2),
    p_tax_bracket VARCHAR(20) DEFAULT 'Standard'
) 
RETURNS DECIMAL(8,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_tax_rate DECIMAL(5,4);
    
    -- Simplified tax calculation based on income brackets
    IF p_gross_earnings <= 60000 THEN
        SET v_tax_rate = 0.18;
    ELSEIF p_gross_earnings <= 120000 THEN
        SET v_tax_rate = 0.28;
    ELSEIF p_gross_earnings <= 250000 THEN
        SET v_tax_rate = 0.35;
    ELSE
        SET v_tax_rate = 0.40;
    END IF;
    
    RETURN p_gross_earnings * v_tax_rate;
    
END //

-- =====================================================
-- PROCESS BONUS PAYMENT PROCEDURE
-- =====================================================
CREATE PROCEDURE process_bonus_payment(
    IN p_staff_id INT,
    IN p_bonus_amount DECIMAL(8,2),
    IN p_bonus_type VARCHAR(50),
    IN p_payroll_period VARCHAR(20),
    IN p_processed_by_user VARCHAR(50)
)
BEGIN
    DECLARE v_payroll_id INT;
    DECLARE v_staff_name VARCHAR(100);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Get staff name
    SELECT CONCAT(given_name, ' ', family_name) INTO v_staff_name
    FROM STAFF_PROFILES WHERE staff_id = p_staff_id;
    
    IF v_staff_name IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Staff member not found';
    END IF;
    
    -- Generate payroll ID
    SELECT COALESCE(MAX(payroll_id), 800000) + 1 INTO v_payroll_id FROM PAYROLL_PROCESSING;
    
    -- Insert bonus transaction
    INSERT INTO PAYROLL_PROCESSING (
        payroll_id, staff_id, payroll_period, processing_date,
        gross_earnings, base_earnings, bonus_amount, net_earnings,
        processing_status, processed_by_user, processing_timestamp
    ) VALUES (
        v_payroll_id, p_staff_id, p_payroll_period, CURDATE(),
        p_bonus_amount, 0, p_bonus_amount, p_bonus_amount,
        'Processed', p_processed_by_user, NOW()
    );
    
    -- Log the bonus payment
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier, new_values, modified_by_user
    ) VALUES (
        'PAYROLL_PROCESSING',
        'INSERT',
        v_payroll_id,
        JSON_OBJECT(
            'staff_id', p_staff_id,
            'staff_name', v_staff_name,
            'bonus_amount', p_bonus_amount,
            'bonus_type', p_bonus_type,
            'payroll_period', p_payroll_period
        ),
        p_processed_by_user
    );
    
    COMMIT;
    
    SELECT 
        CONCAT('Bonus payment processed successfully for ', v_staff_name) AS message,
        v_payroll_id AS payroll_id,
        p_bonus_amount AS bonus_amount;
        
END //

-- =====================================================
-- GET FINANCIAL ANALYTICS PROCEDURE
-- =====================================================
CREATE PROCEDURE get_financial_analytics(
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    -- Monthly payroll analytics
    SELECT 
        DATE_FORMAT(processing_date, '%Y-%m') as month,
        COUNT(DISTINCT staff_id) as staff_paid,
        SUM(gross_earnings) as total_gross,
        SUM(net_earnings) as total_net,
        SUM(tax_deduction) as total_tax,
        AVG(gross_earnings) as avg_gross,
        AVG(net_earnings) as avg_net,
        SUM(total_deductions) as total_deductions,
        SUM(health_insurance_deduction) as total_health_insurance,
        SUM(retirement_contribution) as total_retirement
    FROM PAYROLL_PROCESSING
    WHERE processing_date BETWEEN p_start_date AND p_end_date
    AND processing_status = 'Processed'
    GROUP BY DATE_FORMAT(processing_date, '%Y-%m')
    ORDER BY month;
    
    -- Division-wise cost analysis
    SELECT 
        d.division_name,
        d.division_code,
        COUNT(DISTINCT pp.staff_id) as staff_count,
        SUM(pp.gross_earnings) as total_compensation_cost,
        AVG(pp.gross_earnings) as avg_compensation,
        SUM(pp.total_deductions) as total_deductions,
        d.financial_budget,
        (d.financial_budget - SUM(pp.gross_earnings)) as remaining_budget
    FROM PAYROLL_PROCESSING pp
    JOIN STAFF_PROFILES sp ON pp.staff_id = sp.staff_id
    JOIN DIVISION_INFO d ON sp.division_id = d.division_id
    WHERE pp.processing_date BETWEEN p_start_date AND p_end_date
    AND pp.processing_status = 'Processed'
    GROUP BY d.division_id, d.division_name, d.division_code, d.financial_budget
    ORDER BY total_compensation_cost DESC;
    
    -- Benefits cost analysis
    SELECT 
        bc.benefit_category,
        COUNT(cb.enrollment_id) as total_enrollments,
        SUM(cb.monthly_premium_amount) as total_monthly_cost,
        AVG(cb.monthly_premium_amount) as avg_monthly_cost,
        SUM(cb.dependent_count) as total_dependents
    FROM CORPORATE_BENEFITS cb
    JOIN BENEFITS_CATALOG bc ON cb.benefit_id = bc.benefit_id
    WHERE cb.enrollment_status = 'Active'
    AND cb.enrollment_date BETWEEN p_start_date AND p_end_date
    GROUP BY bc.benefit_category
    ORDER BY total_monthly_cost DESC;
    
END //

-- =====================================================
-- TRACK DIVISION BUDGET PROCEDURE
-- =====================================================
CREATE PROCEDURE track_division_budget(
    IN p_division_id INT,
    IN p_fiscal_year INT
)
BEGIN
    DECLARE v_financial_budget DECIMAL(15,2);
    DECLARE v_actual_spending DECIMAL(15,2);
    DECLARE v_remaining_budget DECIMAL(15,2);
    DECLARE v_budget_utilization DECIMAL(5,2);
    
    -- Get budget allocation
    SELECT financial_budget INTO v_financial_budget
    FROM DIVISION_INFO
    WHERE division_id = p_division_id;
    
    IF v_financial_budget IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Division not found';
    END IF;
    
    -- Calculate actual spending
    SELECT COALESCE(SUM(pp.gross_earnings), 0)
    INTO v_actual_spending
    FROM PAYROLL_PROCESSING pp
    JOIN STAFF_PROFILES sp ON pp.staff_id = sp.staff_id
    WHERE sp.division_id = p_division_id
    AND YEAR(pp.processing_date) = p_fiscal_year
    AND pp.processing_status = 'Processed';
    
    -- Calculate remaining budget and utilization
    SET v_remaining_budget = v_financial_budget - v_actual_spending;
    SET v_budget_utilization = (v_actual_spending / v_financial_budget) * 100;
    
    -- Return budget tracking information
    SELECT 
        p_division_id as division_id,
        p_fiscal_year as fiscal_year,
        v_financial_budget as budget_allocation,
        v_actual_spending as actual_spending,
        v_remaining_budget as remaining_budget,
        v_budget_utilization as budget_utilization_percentage,
        CASE 
            WHEN v_remaining_budget < 0 THEN 'WARNING: Budget exceeded'
            WHEN v_remaining_budget < v_financial_budget * 0.1 THEN 'ALERT: Less than 10% remaining'
            WHEN v_remaining_budget < v_financial_budget * 0.2 THEN 'NOTICE: Less than 20% remaining'
            ELSE 'OK: Sufficient budget remaining'
        END as budget_status;
    
    -- Monthly breakdown
    SELECT 
        DATE_FORMAT(pp.processing_date, '%Y-%m') as month,
        SUM(pp.gross_earnings) as monthly_spending,
        COUNT(DISTINCT pp.staff_id) as staff_paid
    FROM PAYROLL_PROCESSING pp
    JOIN STAFF_PROFILES sp ON pp.staff_id = sp.staff_id
    WHERE sp.division_id = p_division_id
    AND YEAR(pp.processing_date) = p_fiscal_year
    AND pp.processing_status = 'Processed'
    GROUP BY DATE_FORMAT(pp.processing_date, '%Y-%m')
    ORDER BY month;
    
END //

-- =====================================================
-- CALCULATE BENEFITS COST FUNCTION
-- =====================================================
CREATE FUNCTION calculate_benefits_cost(p_staff_id INT) 
RETURNS DECIMAL(8,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_total_cost DECIMAL(8,2) DEFAULT 0;
    
    SELECT COALESCE(SUM(monthly_premium_amount), 0)
    INTO v_total_cost
    FROM CORPORATE_BENEFITS
    WHERE staff_id = p_staff_id AND enrollment_status = 'Active';
    
    RETURN v_total_cost;
    
END //

-- =====================================================
-- GET COMPENSATION COMPARISON REPORT
-- =====================================================
CREATE PROCEDURE get_compensation_comparison_report(
    IN p_division_id INT DEFAULT NULL,
    IN p_job_level VARCHAR(20) DEFAULT NULL
)
BEGIN
    SELECT 
        sp.staff_id,
        sp.employee_number,
        CONCAT(sp.given_name, ' ', sp.family_name) as full_name,
        sp.job_title,
        sp.job_level,
        d.division_name,
        sp.employment_start_date,
        calculate_staff_tenure(sp.staff_id) as tenure_years,
        r.base_compensation,
        r.performance_incentive,
        r.accommodation_allowance,
        r.travel_allowance,
        r.meal_allowance,
        r.special_allowance,
        r.remote_work_allowance,
        (r.base_compensation + r.performance_incentive + r.accommodation_allowance + 
         r.travel_allowance + r.meal_allowance + r.special_allowance + r.remote_work_allowance) as total_compensation,
        pa.overall_score as latest_performance_score,
        pa.review_period as latest_performance_period
    FROM STAFF_PROFILES sp
    LEFT JOIN DIVISION_INFO d ON sp.division_id = d.division_id
    LEFT JOIN REMUNERATION_STRUCTURE r ON sp.staff_id = r.staff_id AND r.effective_to_date IS NULL
    LEFT JOIN PERFORMANCE_ASSESSMENT pa ON sp.staff_id = pa.staff_id 
        AND pa.assessment_status = 'Completed'
        AND pa.assessment_date = (
            SELECT MAX(assessment_date) 
            FROM PERFORMANCE_ASSESSMENT pa2 
            WHERE pa2.staff_id = sp.staff_id AND pa2.assessment_status = 'Completed'
        )
    WHERE sp.work_status = 'Active'
    AND (p_division_id IS NULL OR sp.division_id = p_division_id)
    AND (p_job_level IS NULL OR sp.job_level = p_job_level)
    ORDER BY d.division_name, sp.job_level DESC, total_compensation DESC;
    
    -- Summary statistics
    SELECT 
        COUNT(*) as total_staff,
        AVG(r.base_compensation) as avg_base_compensation,
        MIN(r.base_compensation) as min_base_compensation,
        MAX(r.base_compensation) as max_base_compensation,
        STDDEV(r.base_compensation) as stddev_base_compensation,
        AVG(pa.overall_score) as avg_performance_score
    FROM STAFF_PROFILES sp
    LEFT JOIN REMUNERATION_STRUCTURE r ON sp.staff_id = r.staff_id AND r.effective_to_date IS NULL
    LEFT JOIN PERFORMANCE_ASSESSMENT pa ON sp.staff_id = pa.staff_id 
        AND pa.assessment_status = 'Completed'
        AND pa.assessment_date = (
            SELECT MAX(assessment_date) 
            FROM PERFORMANCE_ASSESSMENT pa2 
            WHERE pa2.staff_id = sp.staff_id AND pa2.assessment_status = 'Completed'
        )
    WHERE sp.work_status = 'Active'
    AND (p_division_id IS NULL OR sp.division_id = p_division_id)
    AND (p_job_level IS NULL OR sp.job_level = p_job_level);
    
END //

DELIMITER ;
