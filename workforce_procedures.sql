-- Corporate Workforce Management System (CWMS) - MySQL Version
-- Workforce Management Stored Procedures

USE cwms_corporate_db;

DELIMITER //

-- =====================================================
-- STAFF ONBOARDING PROCEDURE
-- =====================================================
CREATE PROCEDURE onboard_staff_member(
    IN p_given_name VARCHAR(25),
    IN p_family_name VARCHAR(25),
    IN p_contact_email VARCHAR(50),
    IN p_mobile_number VARCHAR(15),
    IN p_birth_date DATE,
    IN p_gender_identity VARCHAR(20),
    IN p_division_id INT,
    IN p_job_title VARCHAR(50),
    IN p_job_level VARCHAR(20),
    IN p_employment_type VARCHAR(20),
    IN p_base_compensation DECIMAL(10,2),
    IN p_employment_start_date DATE,
    IN p_office_location VARCHAR(50),
    IN p_remote_work_eligible BOOLEAN,
    IN p_emergency_contact_name VARCHAR(100),
    IN p_emergency_contact_phone VARCHAR(15),
    IN p_emergency_contact_relationship VARCHAR(50),
    IN p_skills TEXT,
    IN p_certifications TEXT,
    IN p_created_by_user VARCHAR(50)
)
BEGIN
    DECLARE v_staff_id INT;
    DECLARE v_remuneration_id INT;
    DECLARE v_employee_number VARCHAR(20);
    DECLARE v_fiscal_year INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Generate employee number
    SELECT CONCAT('EMP', LPAD(COALESCE(MAX(CAST(SUBSTRING(employee_number, 4) AS UNSIGNED)), 0) + 1, 3, '0'))
    INTO v_employee_number
    FROM STAFF_PROFILES;
    
    -- Insert staff profile
    INSERT INTO STAFF_PROFILES (
        employee_number, given_name, family_name, contact_email, mobile_number,
        birth_date, gender_identity, employment_start_date, division_id, job_title,
        job_level, employment_type, office_location, remote_work_eligible,
        emergency_contact_name, emergency_contact_phone, emergency_contact_relationship,
        skills, certifications
    ) VALUES (
        v_employee_number, p_given_name, p_family_name, p_contact_email, p_mobile_number,
        p_birth_date, p_gender_identity, p_employment_start_date, p_division_id, p_job_title,
        p_job_level, p_employment_type, p_office_location, p_remote_work_eligible,
        p_emergency_contact_name, p_emergency_contact_phone, p_emergency_contact_relationship,
        p_skills, p_certifications
    );
    
    SET v_staff_id = LAST_INSERT_ID();
    
    -- Generate remuneration ID
    SELECT COALESCE(MAX(remuneration_id), 400000) + 1 INTO v_remuneration_id FROM REMUNERATION_STRUCTURE;
    
    -- Create remuneration structure
    INSERT INTO REMUNERATION_STRUCTURE (
        remuneration_id, staff_id, base_compensation, effective_from_date, created_by_user
    ) VALUES (
        v_remuneration_id, v_staff_id, p_base_compensation, p_employment_start_date, p_created_by_user
    );
    
    -- Initialize leave balances for current fiscal year
    SET v_fiscal_year = YEAR(CURDATE());
    
    INSERT INTO LEAVE_BALANCES (staff_id, leave_type, fiscal_year, total_entitlement, remaining_balance) VALUES
    (v_staff_id, 'Annual', v_fiscal_year, 25.0, 25.0),
    (v_staff_id, 'Sick', v_fiscal_year, 15.0, 15.0),
    (v_staff_id, 'Personal', v_fiscal_year, 5.0, 5.0);
    
    -- Log the action
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier, new_values, modified_by_user
    ) VALUES (
        'STAFF_PROFILES',
        'INSERT',
        v_staff_id,
        JSON_OBJECT(
            'employee_number', v_employee_number,
            'name', CONCAT(p_given_name, ' ', p_family_name),
            'email', p_contact_email,
            'division_id', p_division_id,
            'job_title', p_job_title,
            'employment_start_date', p_employment_start_date
        ),
        p_created_by_user
    );
    
    COMMIT;
    
    SELECT 
        CONCAT('Staff member onboarded successfully. Staff ID: ', v_staff_id, ', Employee Number: ', v_employee_number) AS message,
        v_staff_id AS staff_id,
        v_employee_number AS employee_number;
        
END //

-- =====================================================
-- STAFF TERMINATION PROCEDURE
-- =====================================================
CREATE PROCEDURE terminate_staff_member(
    IN p_staff_id INT,
    IN p_separation_date DATE,
    IN p_termination_reason TEXT,
    IN p_modified_by_user VARCHAR(50)
)
BEGIN
    DECLARE v_old_status VARCHAR(20);
    DECLARE v_old_values JSON;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Get current status and create old values JSON
    SELECT 
        work_status,
        JSON_OBJECT(
            'work_status', work_status,
            'separation_date', separation_date,
            'last_modified', last_modified
        )
    INTO v_old_status, v_old_values
    FROM STAFF_PROFILES 
    WHERE staff_id = p_staff_id;
    
    IF v_old_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Staff member not found';
    END IF;
    
    -- Update staff status
    UPDATE STAFF_PROFILES 
    SET work_status = 'Terminated',
        separation_date = p_separation_date,
        last_modified = NOW()
    WHERE staff_id = p_staff_id;
    
    -- End remuneration structure
    UPDATE REMUNERATION_STRUCTURE 
    SET effective_to_date = p_separation_date
    WHERE staff_id = p_staff_id AND effective_to_date IS NULL;
    
    -- End active project assignments
    UPDATE PROJECT_ASSIGNMENTS
    SET project_status = 'Completed',
        assignment_end_date = p_separation_date
    WHERE staff_id = p_staff_id AND project_status = 'Active';
    
    -- End active training records
    UPDATE TRAINING_RECORDS
    SET training_status = 'Cancelled'
    WHERE staff_id = p_staff_id AND training_status IN ('Scheduled', 'In Progress');
    
    -- Log the action
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier, previous_values, new_values, modified_by_user
    ) VALUES (
        'STAFF_PROFILES',
        'UPDATE',
        p_staff_id,
        v_old_values,
        JSON_OBJECT(
            'work_status', 'Terminated',
            'separation_date', p_separation_date,
            'termination_reason', p_termination_reason,
            'last_modified', NOW()
        ),
        p_modified_by_user
    );
    
    COMMIT;
    
    SELECT CONCAT('Staff member terminated successfully. Staff ID: ', p_staff_id) AS message;
    
END //

-- =====================================================
-- UPDATE STAFF INFORMATION PROCEDURE
-- =====================================================
CREATE PROCEDURE update_staff_information(
    IN p_staff_id INT,
    IN p_field_name VARCHAR(50),
    IN p_new_value TEXT,
    IN p_modified_by_user VARCHAR(50)
)
BEGIN
    DECLARE v_old_value TEXT;
    DECLARE v_sql TEXT;
    DECLARE v_affected_rows INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Get old value for audit
    SET @sql = CONCAT('SELECT ', p_field_name, ' INTO @old_value FROM STAFF_PROFILES WHERE staff_id = ?');
    PREPARE stmt FROM @sql;
    EXECUTE stmt USING p_staff_id;
    DEALLOCATE PREPARE stmt;
    
    SET v_old_value = @old_value;
    
    -- Update the field
    SET v_sql = CONCAT('UPDATE STAFF_PROFILES SET ', p_field_name, ' = ?, last_modified = NOW() WHERE staff_id = ?');
    PREPARE stmt FROM v_sql;
    EXECUTE stmt USING p_new_value, p_staff_id;
    SET v_affected_rows = ROW_COUNT();
    DEALLOCATE PREPARE stmt;
    
    IF v_affected_rows = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Staff member not found or no changes made';
    END IF;
    
    -- Log the change
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier, previous_values, new_values, modified_by_user
    ) VALUES (
        'STAFF_PROFILES',
        'UPDATE',
        p_staff_id,
        JSON_OBJECT(p_field_name, v_old_value),
        JSON_OBJECT(p_field_name, p_new_value),
        p_modified_by_user
    );
    
    COMMIT;
    
    SELECT CONCAT('Staff information updated successfully. Field: ', p_field_name) AS message;
    
END //

-- =====================================================
-- STAFF TRANSFER PROCEDURE
-- =====================================================
CREATE PROCEDURE transfer_staff_member(
    IN p_staff_id INT,
    IN p_new_division_id INT,
    IN p_new_job_title VARCHAR(50),
    IN p_new_job_level VARCHAR(20),
    IN p_effective_date DATE,
    IN p_transfer_reason TEXT,
    IN p_modified_by_user VARCHAR(50)
)
BEGIN
    DECLARE v_old_division INT;
    DECLARE v_old_job_title VARCHAR(50);
    DECLARE v_old_job_level VARCHAR(20);
    DECLARE v_old_values JSON;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Get current division and job information
    SELECT 
        division_id, job_title, job_level,
        JSON_OBJECT(
            'division_id', division_id,
            'job_title', job_title,
            'job_level', job_level,
            'last_modified', last_modified
        )
    INTO v_old_division, v_old_job_title, v_old_job_level, v_old_values
    FROM STAFF_PROFILES 
    WHERE staff_id = p_staff_id;
    
    IF v_old_division IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Staff member not found';
    END IF;
    
    -- Update staff member
    UPDATE STAFF_PROFILES 
    SET division_id = p_new_division_id,
        job_title = p_new_job_title,
        job_level = p_new_job_level,
        last_modified = NOW()
    WHERE staff_id = p_staff_id;
    
    -- Log the transfer
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier, previous_values, new_values, modified_by_user
    ) VALUES (
        'STAFF_PROFILES',
        'UPDATE',
        p_staff_id,
        v_old_values,
        JSON_OBJECT(
            'division_id', p_new_division_id,
            'job_title', p_new_job_title,
            'job_level', p_new_job_level,
            'transfer_reason', p_transfer_reason,
            'effective_date', p_effective_date,
            'last_modified', NOW()
        ),
        p_modified_by_user
    );
    
    COMMIT;
    
    SELECT CONCAT('Staff member transferred successfully from Division ', v_old_division, ' to Division ', p_new_division_id) AS message;
    
END //

-- =====================================================
-- PERFORMANCE ASSESSMENT PROCEDURE
-- =====================================================
CREATE PROCEDURE conduct_performance_assessment(
    IN p_staff_id INT,
    IN p_assessor_id INT,
    IN p_overall_score DECIMAL(3,1),
    IN p_technical_expertise DECIMAL(3,1),
    IN p_communication_ability DECIMAL(3,1),
    IN p_leadership_skills DECIMAL(3,1),
    IN p_collaboration_skills DECIMAL(3,1),
    IN p_work_efficiency DECIMAL(3,1),
    IN p_attendance_rating DECIMAL(3,1),
    IN p_goal_achievement_score DECIMAL(3,1),
    IN p_innovation_score DECIMAL(3,1),
    IN p_customer_focus_score DECIMAL(3,1),
    IN p_assessment_notes TEXT,
    IN p_goals_for_next_period TEXT,
    IN p_development_plan TEXT,
    IN p_review_period VARCHAR(20),
    IN p_assessment_date DATE
)
BEGIN
    DECLARE v_assessment_id INT;
    DECLARE v_next_review_date DATE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Generate assessment ID
    SELECT COALESCE(MAX(assessment_id), 600000) + 1 INTO v_assessment_id FROM PERFORMANCE_ASSESSMENT;
    
    -- Calculate next review date (6 months from assessment date)
    SET v_next_review_date = DATE_ADD(p_assessment_date, INTERVAL 6 MONTH);
    
    -- Insert performance assessment
    INSERT INTO PERFORMANCE_ASSESSMENT (
        assessment_id, staff_id, review_period, assessment_date,
        overall_score, technical_expertise, communication_ability, leadership_skills,
        collaboration_skills, work_efficiency, attendance_rating, goal_achievement_score,
        innovation_score, customer_focus_score, assessor_id, assessment_notes,
        goals_for_next_period, development_plan, next_review_date, assessment_status
    ) VALUES (
        v_assessment_id, p_staff_id, p_review_period, p_assessment_date,
        p_overall_score, p_technical_expertise, p_communication_ability, p_leadership_skills,
        p_collaboration_skills, p_work_efficiency, p_attendance_rating, p_goal_achievement_score,
        p_innovation_score, p_customer_focus_score, p_assessor_id, p_assessment_notes,
        p_goals_for_next_period, p_development_plan, v_next_review_date, 'Completed'
    );
    
    -- Log the assessment
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier, new_values, modified_by_user
    ) VALUES (
        'PERFORMANCE_ASSESSMENT',
        'INSERT',
        v_assessment_id,
        JSON_OBJECT(
            'staff_id', p_staff_id,
            'review_period', p_review_period,
            'overall_score', p_overall_score,
            'assessor_id', p_assessor_id,
            'assessment_date', p_assessment_date
        ),
        (SELECT username FROM USER_ACCOUNTS WHERE user_id = p_assessor_id)
    );
    
    COMMIT;
    
    SELECT CONCAT('Performance assessment completed successfully. Assessment ID: ', v_assessment_id) AS message;
    
END //

-- =====================================================
-- GET DIVISION STATISTICS FUNCTION
-- =====================================================
CREATE PROCEDURE get_division_statistics(IN p_division_id INT)
BEGIN
    SELECT 
        d.division_name,
        d.division_code,
        d.division_type,
        d.financial_budget,
        d.office_location,
        COUNT(s.staff_id) as staff_count,
        COUNT(CASE WHEN s.work_status = 'Active' THEN 1 END) as active_staff_count,
        COUNT(CASE WHEN s.work_status = 'On Leave' THEN 1 END) as on_leave_count,
        COUNT(CASE WHEN s.work_status = 'Terminated' THEN 1 END) as terminated_count,
        AVG(r.base_compensation) as avg_compensation,
        MIN(r.base_compensation) as min_compensation,
        MAX(r.base_compensation) as max_compensation,
        SUM(r.base_compensation) as total_compensation_budget,
        AVG(pa.overall_score) as avg_performance_score,
        COUNT(pa.assessment_id) as performance_assessments_count
    FROM DIVISION_INFO d
    LEFT JOIN STAFF_PROFILES s ON d.division_id = s.division_id
    LEFT JOIN REMUNERATION_STRUCTURE r ON s.staff_id = r.staff_id AND r.effective_to_date IS NULL
    LEFT JOIN PERFORMANCE_ASSESSMENT pa ON s.staff_id = pa.staff_id AND pa.assessment_status = 'Completed'
    WHERE d.division_id = p_division_id
    GROUP BY d.division_id, d.division_name, d.division_code, d.division_type, d.financial_budget, d.office_location;
    
END //

-- =====================================================
-- CALCULATE STAFF TENURE FUNCTION
-- =====================================================
CREATE FUNCTION calculate_staff_tenure(p_staff_id INT) 
RETURNS DECIMAL(5,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_employment_start_date DATE;
    DECLARE v_separation_date DATE;
    DECLARE v_tenure_years DECIMAL(5,2);
    
    SELECT employment_start_date, separation_date 
    INTO v_employment_start_date, v_separation_date
    FROM STAFF_PROFILES 
    WHERE staff_id = p_staff_id;
    
    IF v_employment_start_date IS NULL THEN
        RETURN NULL;
    END IF;
    
    IF v_separation_date IS NULL THEN
        SET v_tenure_years = TIMESTAMPDIFF(MONTH, v_employment_start_date, CURDATE()) / 12.0;
    ELSE
        SET v_tenure_years = TIMESTAMPDIFF(MONTH, v_employment_start_date, v_separation_date) / 12.0;
    END IF;
    
    RETURN ROUND(v_tenure_years, 2);
    
END //

-- =====================================================
-- GET STAFF SUMMARY REPORT
-- =====================================================
CREATE PROCEDURE get_staff_summary_report(
    IN p_division_id INT DEFAULT NULL,
    IN p_work_status VARCHAR(20) DEFAULT NULL,
    IN p_employment_type VARCHAR(20) DEFAULT NULL
)
BEGIN
    SELECT 
        s.staff_id,
        s.employee_number,
        CONCAT(s.given_name, ' ', s.family_name) as full_name,
        s.contact_email,
        s.job_title,
        s.job_level,
        s.employment_type,
        s.work_status,
        s.employment_start_date,
        calculate_staff_tenure(s.staff_id) as tenure_years,
        d.division_name,
        d.division_code,
        r.base_compensation,
        r.performance_incentive,
        (r.base_compensation + r.performance_incentive + r.accommodation_allowance + 
         r.travel_allowance + r.meal_allowance + r.special_allowance + r.remote_work_allowance) as total_compensation,
        pa.overall_score as latest_performance_score,
        pa.review_period as latest_performance_period,
        lb_annual.remaining_balance as annual_leave_balance,
        lb_sick.remaining_balance as sick_leave_balance
    FROM STAFF_PROFILES s
    LEFT JOIN DIVISION_INFO d ON s.division_id = d.division_id
    LEFT JOIN REMUNERATION_STRUCTURE r ON s.staff_id = r.staff_id AND r.effective_to_date IS NULL
    LEFT JOIN PERFORMANCE_ASSESSMENT pa ON s.staff_id = pa.staff_id 
        AND pa.assessment_status = 'Completed'
        AND pa.assessment_date = (
            SELECT MAX(assessment_date) 
            FROM PERFORMANCE_ASSESSMENT pa2 
            WHERE pa2.staff_id = s.staff_id AND pa2.assessment_status = 'Completed'
        )
    LEFT JOIN LEAVE_BALANCES lb_annual ON s.staff_id = lb_annual.staff_id 
        AND lb_annual.leave_type = 'Annual' AND lb_annual.fiscal_year = YEAR(CURDATE())
    LEFT JOIN LEAVE_BALANCES lb_sick ON s.staff_id = lb_sick.staff_id 
        AND lb_sick.leave_type = 'Sick' AND lb_sick.fiscal_year = YEAR(CURDATE())
    WHERE (p_division_id IS NULL OR s.division_id = p_division_id)
        AND (p_work_status IS NULL OR s.work_status = p_work_status)
        AND (p_employment_type IS NULL OR s.employment_type = p_employment_type)
    ORDER BY s.employee_number;
    
END //

-- =====================================================
-- GET STAFF SKILLS MATRIX
-- =====================================================
CREATE PROCEDURE get_staff_skills_matrix(IN p_division_id INT DEFAULT NULL)
BEGIN
    SELECT 
        s.staff_id,
        CONCAT(s.given_name, ' ', s.family_name) as full_name,
        s.job_title,
        s.job_level,
        d.division_name,
        s.skills,
        s.certifications,
        COUNT(tr.training_id) as completed_trainings,
        COUNT(CASE WHEN tr.training_status = 'Completed' THEN 1 END) as successful_trainings,
        AVG(tr.score_percentage) as avg_training_score,
        pa.overall_score as latest_performance_score,
        pa.technical_expertise,
        pa.innovation_score
    FROM STAFF_PROFILES s
    LEFT JOIN DIVISION_INFO d ON s.division_id = d.division_id
    LEFT JOIN TRAINING_RECORDS tr ON s.staff_id = tr.staff_id
    LEFT JOIN PERFORMANCE_ASSESSMENT pa ON s.staff_id = pa.staff_id 
        AND pa.assessment_status = 'Completed'
        AND pa.assessment_date = (
            SELECT MAX(assessment_date) 
            FROM PERFORMANCE_ASSESSMENT pa2 
            WHERE pa2.staff_id = s.staff_id AND pa2.assessment_status = 'Completed'
        )
    WHERE (p_division_id IS NULL OR s.division_id = p_division_id)
        AND s.work_status = 'Active'
    GROUP BY s.staff_id, s.given_name, s.family_name, s.job_title, s.job_level, 
             d.division_name, s.skills, s.certifications, pa.overall_score, 
             pa.technical_expertise, pa.innovation_score
    ORDER BY d.division_name, s.job_level DESC, s.given_name;
    
END //

DELIMITER ;
