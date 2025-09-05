-- Corporate Workforce Management System (CWMS) - MySQL Version
-- Comprehensive Audit and Trigger System

USE cwms_corporate_db;

DELIMITER //

-- =====================================================
-- STAFF PROFILE AUDIT TRIGGERS
-- =====================================================

-- Trigger for Staff Profile INSERT operations
CREATE TRIGGER trg_staff_profile_audit_insert
    AFTER INSERT ON STAFF_PROFILES
    FOR EACH ROW
BEGIN
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier,
        new_values, modified_by_user, modification_timestamp,
        ip_address, session_identifier
    ) VALUES (
        'STAFF_PROFILES',
        'INSERT',
        NEW.staff_id,
        JSON_OBJECT(
            'employee_number', NEW.employee_number,
            'name', CONCAT(NEW.given_name, ' ', NEW.family_name),
            'email', NEW.contact_email,
            'mobile_number', NEW.mobile_number,
            'birth_date', NEW.birth_date,
            'gender_identity', NEW.gender_identity,
            'employment_start_date', NEW.employment_start_date,
            'division_id', NEW.division_id,
            'job_title', NEW.job_title,
            'job_level', NEW.job_level,
            'employment_type', NEW.employment_type,
            'work_status', NEW.work_status,
            'office_location', NEW.office_location,
            'remote_work_eligible', NEW.remote_work_eligible,
            'emergency_contact_name', NEW.emergency_contact_name,
            'emergency_contact_phone', NEW.emergency_contact_phone,
            'skills', NEW.skills,
            'certifications', NEW.certifications
        ),
        USER(),
        NOW(),
        @audit_ip_address,
        @audit_session_id
    );
END //

-- Trigger for Staff Profile UPDATE operations
CREATE TRIGGER trg_staff_profile_audit_update
    AFTER UPDATE ON STAFF_PROFILES
    FOR EACH ROW
BEGIN
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier,
        previous_values, new_values, modified_by_user, modification_timestamp,
        ip_address, session_identifier
    ) VALUES (
        'STAFF_PROFILES',
        'UPDATE',
        NEW.staff_id,
        JSON_OBJECT(
            'employee_number', OLD.employee_number,
            'name', CONCAT(OLD.given_name, ' ', OLD.family_name),
            'email', OLD.contact_email,
            'mobile_number', OLD.mobile_number,
            'birth_date', OLD.birth_date,
            'gender_identity', OLD.gender_identity,
            'employment_start_date', OLD.employment_start_date,
            'division_id', OLD.division_id,
            'job_title', OLD.job_title,
            'job_level', OLD.job_level,
            'employment_type', OLD.employment_type,
            'work_status', OLD.work_status,
            'office_location', OLD.office_location,
            'remote_work_eligible', OLD.remote_work_eligible,
            'emergency_contact_name', OLD.emergency_contact_name,
            'emergency_contact_phone', OLD.emergency_contact_phone,
            'skills', OLD.skills,
            'certifications', OLD.certifications,
            'last_modified', OLD.last_modified
        ),
        JSON_OBJECT(
            'employee_number', NEW.employee_number,
            'name', CONCAT(NEW.given_name, ' ', NEW.family_name),
            'email', NEW.contact_email,
            'mobile_number', NEW.mobile_number,
            'birth_date', NEW.birth_date,
            'gender_identity', NEW.gender_identity,
            'employment_start_date', NEW.employment_start_date,
            'division_id', NEW.division_id,
            'job_title', NEW.job_title,
            'job_level', NEW.job_level,
            'employment_type', NEW.employment_type,
            'work_status', NEW.work_status,
            'office_location', NEW.office_location,
            'remote_work_eligible', NEW.remote_work_eligible,
            'emergency_contact_name', NEW.emergency_contact_name,
            'emergency_contact_phone', NEW.emergency_contact_phone,
            'skills', NEW.skills,
            'certifications', NEW.certifications,
            'last_modified', NEW.last_modified
        ),
        USER(),
        NOW(),
        @audit_ip_address,
        @audit_session_id
    );
END //

-- Trigger for Staff Profile DELETE operations
CREATE TRIGGER trg_staff_profile_audit_delete
    AFTER DELETE ON STAFF_PROFILES
    FOR EACH ROW
BEGIN
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier,
        previous_values, modified_by_user, modification_timestamp,
        ip_address, session_identifier
    ) VALUES (
        'STAFF_PROFILES',
        'DELETE',
        OLD.staff_id,
        JSON_OBJECT(
            'employee_number', OLD.employee_number,
            'name', CONCAT(OLD.given_name, ' ', OLD.family_name),
            'email', OLD.contact_email,
            'mobile_number', OLD.mobile_number,
            'birth_date', OLD.birth_date,
            'gender_identity', OLD.gender_identity,
            'employment_start_date', OLD.employment_start_date,
            'division_id', OLD.division_id,
            'job_title', OLD.job_title,
            'job_level', OLD.job_level,
            'employment_type', OLD.employment_type,
            'work_status', OLD.work_status,
            'office_location', OLD.office_location,
            'remote_work_eligible', OLD.remote_work_eligible,
            'emergency_contact_name', OLD.emergency_contact_name,
            'emergency_contact_phone', OLD.emergency_contact_phone,
            'skills', OLD.skills,
            'certifications', OLD.certifications,
            'last_modified', OLD.last_modified
        ),
        USER(),
        NOW(),
        @audit_ip_address,
        @audit_session_id
    );
END //

-- =====================================================
-- REMUNERATION STRUCTURE AUDIT TRIGGERS
-- =====================================================

-- Trigger for Remuneration Structure INSERT operations
CREATE TRIGGER trg_remuneration_audit_insert
    AFTER INSERT ON REMUNERATION_STRUCTURE
    FOR EACH ROW
BEGIN
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier,
        new_values, modified_by_user, modification_timestamp,
        ip_address, session_identifier
    ) VALUES (
        'REMUNERATION_STRUCTURE',
        'INSERT',
        NEW.remuneration_id,
        JSON_OBJECT(
            'remuneration_id', NEW.remuneration_id,
            'staff_id', NEW.staff_id,
            'base_compensation', NEW.base_compensation,
            'performance_incentive', NEW.performance_incentive,
            'accommodation_allowance', NEW.accommodation_allowance,
            'travel_allowance', NEW.travel_allowance,
            'meal_allowance', NEW.meal_allowance,
            'special_allowance', NEW.special_allowance,
            'remote_work_allowance', NEW.remote_work_allowance,
            'performance_bonus', NEW.performance_bonus,
            'effective_from_date', NEW.effective_from_date,
            'effective_to_date', NEW.effective_to_date,
            'employment_category', NEW.employment_category,
            'currency_code', NEW.currency_code,
            'approval_status', NEW.approval_status,
            'approved_by', NEW.approved_by,
            'approval_date', NEW.approval_date,
            'approval_notes', NEW.approval_notes
        ),
        USER(),
        NOW(),
        @audit_ip_address,
        @audit_session_id
    );
END //

-- Trigger for Remuneration Structure UPDATE operations
CREATE TRIGGER trg_remuneration_audit_update
    AFTER UPDATE ON REMUNERATION_STRUCTURE
    FOR EACH ROW
BEGIN
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier,
        previous_values, new_values, modified_by_user, modification_timestamp,
        ip_address, session_identifier
    ) VALUES (
        'REMUNERATION_STRUCTURE',
        'UPDATE',
        NEW.remuneration_id,
        JSON_OBJECT(
            'base_compensation', OLD.base_compensation,
            'performance_incentive', OLD.performance_incentive,
            'accommodation_allowance', OLD.accommodation_allowance,
            'travel_allowance', OLD.travel_allowance,
            'meal_allowance', OLD.meal_allowance,
            'special_allowance', OLD.special_allowance,
            'remote_work_allowance', OLD.remote_work_allowance,
            'performance_bonus', OLD.performance_bonus,
            'effective_from_date', OLD.effective_from_date,
            'effective_to_date', OLD.effective_to_date,
            'approval_status', OLD.approval_status,
            'approved_by', OLD.approved_by,
            'approval_date', OLD.approval_date,
            'approval_notes', OLD.approval_notes,
            'updated_at', OLD.updated_at
        ),
        JSON_OBJECT(
            'base_compensation', NEW.base_compensation,
            'performance_incentive', NEW.performance_incentive,
            'accommodation_allowance', NEW.accommodation_allowance,
            'travel_allowance', NEW.travel_allowance,
            'meal_allowance', NEW.meal_allowance,
            'special_allowance', NEW.special_allowance,
            'remote_work_allowance', NEW.remote_work_allowance,
            'performance_bonus', NEW.performance_bonus,
            'effective_from_date', NEW.effective_from_date,
            'effective_to_date', NEW.effective_to_date,
            'approval_status', NEW.approval_status,
            'approved_by', NEW.approved_by,
            'approval_date', NEW.approval_date,
            'approval_notes', NEW.approval_notes,
            'updated_at', NEW.updated_at
        ),
        USER(),
        NOW(),
        @audit_ip_address,
        @audit_session_id
    );
END //

-- =====================================================
-- PAYROLL PROCESSING AUDIT TRIGGERS
-- =====================================================

-- Trigger for Payroll Processing INSERT operations
CREATE TRIGGER trg_payroll_audit_insert
    AFTER INSERT ON PAYROLL_PROCESSING
    FOR EACH ROW
BEGIN
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier,
        new_values, modified_by_user, modification_timestamp,
        ip_address, session_identifier
    ) VALUES (
        'PAYROLL_PROCESSING',
        'INSERT',
        NEW.payroll_id,
        JSON_OBJECT(
            'payroll_id', NEW.payroll_id,
            'staff_id', NEW.staff_id,
            'payroll_period', NEW.payroll_period,
            'processing_date', NEW.processing_date,
            'gross_earnings', NEW.gross_earnings,
            'base_earnings', NEW.base_earnings,
            'total_allowances', NEW.total_allowances,
            'total_deductions', NEW.total_deductions,
            'net_earnings', NEW.net_earnings,
            'bonus_amount', NEW.bonus_amount,
            'overtime_earnings', NEW.overtime_earnings,
            'tax_deduction', NEW.tax_deduction,
            'social_security_contribution', NEW.social_security_contribution,
            'health_insurance_deduction', NEW.health_insurance_deduction,
            'retirement_contribution', NEW.retirement_contribution,
            'payment_method', NEW.payment_method,
            'processing_status', NEW.processing_status,
            'processed_by_user', NEW.processed_by_user
        ),
        USER(),
        NOW(),
        @audit_ip_address,
        @audit_session_id
    );
END //

-- =====================================================
-- PERFORMANCE ASSESSMENT AUDIT TRIGGERS
-- =====================================================

-- Trigger for Performance Assessment INSERT operations
CREATE TRIGGER trg_performance_audit_insert
    AFTER INSERT ON PERFORMANCE_ASSESSMENT
    FOR EACH ROW
BEGIN
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier,
        new_values, modified_by_user, modification_timestamp,
        ip_address, session_identifier
    ) VALUES (
        'PERFORMANCE_ASSESSMENT',
        'INSERT',
        NEW.assessment_id,
        JSON_OBJECT(
            'assessment_id', NEW.assessment_id,
            'staff_id', NEW.staff_id,
            'review_period', NEW.review_period,
            'assessment_date', NEW.assessment_date,
            'overall_score', NEW.overall_score,
            'technical_expertise', NEW.technical_expertise,
            'communication_ability', NEW.communication_ability,
            'leadership_skills', NEW.leadership_skills,
            'collaboration_skills', NEW.collaboration_skills,
            'work_efficiency', NEW.work_efficiency,
            'attendance_rating', NEW.attendance_rating,
            'goal_achievement_score', NEW.goal_achievement_score,
            'innovation_score', NEW.innovation_score,
            'customer_focus_score', NEW.customer_focus_score,
            'assessor_id', NEW.assessor_id,
            'assessment_status', NEW.assessment_status,
            'next_review_date', NEW.next_review_date
        ),
        USER(),
        NOW(),
        @audit_ip_address,
        @audit_session_id
    );
END //

-- =====================================================
-- BENEFITS ENROLLMENT AUDIT TRIGGERS
-- =====================================================

-- Trigger for Benefits Enrollment INSERT operations
CREATE TRIGGER trg_benefits_audit_insert
    AFTER INSERT ON CORPORATE_BENEFITS
    FOR EACH ROW
BEGIN
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier,
        new_values, modified_by_user, modification_timestamp,
        ip_address, session_identifier
    ) VALUES (
        'CORPORATE_BENEFITS',
        'INSERT',
        NEW.enrollment_id,
        JSON_OBJECT(
            'enrollment_id', NEW.enrollment_id,
            'staff_id', NEW.staff_id,
            'benefit_id', NEW.benefit_id,
            'enrollment_date', NEW.enrollment_date,
            'coverage_start_date', NEW.coverage_start_date,
            'coverage_end_date', NEW.coverage_end_date,
            'dependent_count', NEW.dependent_count,
            'monthly_premium_amount', NEW.monthly_premium_amount,
            'enrollment_status', NEW.enrollment_status
        ),
        USER(),
        NOW(),
        @audit_ip_address,
        @audit_session_id
    );
END //

-- =====================================================
-- ATTENDANCE MANAGEMENT AUDIT TRIGGERS
-- =====================================================

-- Trigger for Attendance Management INSERT operations
CREATE TRIGGER trg_attendance_audit_insert
    AFTER INSERT ON ATTENDANCE_MANAGEMENT
    FOR EACH ROW
BEGIN
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier,
        new_values, modified_by_user, modification_timestamp,
        ip_address, session_identifier
    ) VALUES (
        'ATTENDANCE_MANAGEMENT',
        'INSERT',
        NEW.attendance_id,
        JSON_OBJECT(
            'attendance_id', NEW.attendance_id,
            'staff_id', NEW.staff_id,
            'leave_category', NEW.leave_category,
            'leave_start_date', NEW.leave_start_date,
            'leave_end_date', NEW.leave_end_date,
            'total_leave_days', NEW.total_leave_days,
            'leave_reason', NEW.leave_reason,
            'approval_status', NEW.approval_status,
            'approved_by_id', NEW.approved_by_id,
            'approval_date', NEW.approval_date,
            'approval_notes', NEW.approval_notes
        ),
        USER(),
        NOW(),
        @audit_ip_address,
        @audit_session_id
    );
END //

-- Trigger for Attendance Management UPDATE operations (for approval status changes)
CREATE TRIGGER trg_attendance_audit_update
    AFTER UPDATE ON ATTENDANCE_MANAGEMENT
    FOR EACH ROW
BEGIN
    -- Only log if approval status changed
    IF OLD.approval_status != NEW.approval_status THEN
        INSERT INTO SYSTEM_AUDIT (
            table_name, operation_type, record_identifier,
            previous_values, new_values, modified_by_user, modification_timestamp,
            ip_address, session_identifier
        ) VALUES (
            'ATTENDANCE_MANAGEMENT',
            'UPDATE',
            NEW.attendance_id,
            JSON_OBJECT(
                'approval_status', OLD.approval_status,
                'approved_by_id', OLD.approved_by_id,
                'approval_date', OLD.approval_date,
                'approval_notes', OLD.approval_notes
            ),
            JSON_OBJECT(
                'approval_status', NEW.approval_status,
                'approved_by_id', NEW.approved_by_id,
                'approval_date', NEW.approval_date,
                'approval_notes', NEW.approval_notes,
                'updated_at', NEW.updated_at
            ),
            USER(),
            NOW(),
            @audit_ip_address,
            @audit_session_id
        );
    END IF;
END //

-- =====================================================
-- DOCUMENT MANAGEMENT AUDIT TRIGGERS
-- =====================================================

-- Trigger for Document Management INSERT operations
CREATE TRIGGER trg_document_audit_insert
    AFTER INSERT ON DOCUMENT_MANAGEMENT
    FOR EACH ROW
BEGIN
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier,
        new_values, modified_by_user, modification_timestamp,
        ip_address, session_identifier
    ) VALUES (
        'DOCUMENT_MANAGEMENT',
        'INSERT',
        NEW.document_id,
        JSON_OBJECT(
            'document_id', NEW.document_id,
            'staff_id', NEW.staff_id,
            'document_type', NEW.document_type,
            'document_title', NEW.document_title,
            'file_path', NEW.file_path,
            'file_size', NEW.file_size,
            'file_type', NEW.file_type,
            'upload_date', NEW.upload_date,
            'expiry_date', NEW.expiry_date,
            'is_required', NEW.is_required,
            'document_status', NEW.document_status
        ),
        USER(),
        NOW(),
        @audit_ip_address,
        @audit_session_id
    );
END //

-- =====================================================
-- TRAINING RECORDS AUDIT TRIGGERS
-- =====================================================

-- Trigger for Training Records INSERT operations
CREATE TRIGGER trg_training_audit_insert
    AFTER INSERT ON TRAINING_RECORDS
    FOR EACH ROW
BEGIN
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier,
        new_values, modified_by_user, modification_timestamp,
        ip_address, session_identifier
    ) VALUES (
        'TRAINING_RECORDS',
        'INSERT',
        NEW.training_id,
        JSON_OBJECT(
            'training_id', NEW.training_id,
            'staff_id', NEW.staff_id,
            'training_name', NEW.training_name,
            'training_type', NEW.training_type,
            'training_provider', NEW.training_provider,
            'training_start_date', NEW.training_start_date,
            'training_end_date', NEW.training_end_date,
            'training_duration_hours', NEW.training_duration_hours,
            'training_cost', NEW.training_cost,
            'training_status', NEW.training_status,
            'score_percentage', NEW.score_percentage,
            'certificate_issued', NEW.certificate_issued
        ),
        USER(),
        NOW(),
        @audit_ip_address,
        @audit_session_id
    );
END //

-- =====================================================
-- USER ACCOUNTS AUDIT TRIGGERS
-- =====================================================

-- Trigger for User Accounts INSERT operations
CREATE TRIGGER trg_user_accounts_audit_insert
    AFTER INSERT ON USER_ACCOUNTS
    FOR EACH ROW
BEGIN
    INSERT INTO SYSTEM_AUDIT (
        table_name, operation_type, record_identifier,
        new_values, modified_by_user, modification_timestamp,
        ip_address, session_identifier
    ) VALUES (
        'USER_ACCOUNTS',
        'INSERT',
        NEW.user_id,
        JSON_OBJECT(
            'user_id', NEW.user_id,
            'username', NEW.username,
            'email', NEW.email,
            'role_id', NEW.role_id,
            'staff_id', NEW.staff_id,
            'is_active', NEW.is_active,
            'account_locked', NEW.account_locked
        ),
        USER(),
        NOW(),
        @audit_ip_address,
        @audit_session_id
    );
END //

-- Trigger for User Accounts UPDATE operations
CREATE TRIGGER trg_user_accounts_audit_update
    AFTER UPDATE ON USER_ACCOUNTS
    FOR EACH ROW
BEGIN
    -- Log significant changes
    IF OLD.is_active != NEW.is_active OR OLD.account_locked != NEW.account_locked OR OLD.role_id != NEW.role_id THEN
        INSERT INTO SYSTEM_AUDIT (
            table_name, operation_type, record_identifier,
            previous_values, new_values, modified_by_user, modification_timestamp,
            ip_address, session_identifier
        ) VALUES (
            'USER_ACCOUNTS',
            'UPDATE',
            NEW.user_id,
            JSON_OBJECT(
                'is_active', OLD.is_active,
                'account_locked', OLD.account_locked,
                'role_id', OLD.role_id,
                'last_login', OLD.last_login,
                'failed_login_attempts', OLD.failed_login_attempts
            ),
            JSON_OBJECT(
                'is_active', NEW.is_active,
                'account_locked', NEW.account_locked,
                'role_id', NEW.role_id,
                'last_login', NEW.last_login,
                'failed_login_attempts', NEW.failed_login_attempts,
                'updated_at', NEW.updated_at
            ),
            USER(),
            NOW(),
            @audit_ip_address,
            @audit_session_id
        );
    END IF;
END //

-- =====================================================
-- VALIDATION TRIGGERS
-- =====================================================

-- Trigger for Payroll Processing validation
CREATE TRIGGER trg_payroll_validation
    BEFORE INSERT ON PAYROLL_PROCESSING
    FOR EACH ROW
BEGIN
    DECLARE v_staff_status VARCHAR(20);
    DECLARE v_work_status VARCHAR(20);
    
    -- Check if staff exists and is active
    SELECT work_status INTO v_work_status
    FROM STAFF_PROFILES
    WHERE staff_id = NEW.staff_id;
    
    IF v_work_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Staff member not found';
    END IF;
    
    IF v_work_status != 'Active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot process payroll for inactive staff member';
    END IF;
    
    -- Validate earnings amounts
    IF NEW.gross_earnings <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Gross earnings must be greater than zero';
    END IF;
    
    IF NEW.net_earnings <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Net earnings must be greater than zero';
    END IF;
    
    IF NEW.net_earnings > NEW.gross_earnings THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Net earnings cannot exceed gross earnings';
    END IF;
    
    -- Set default values
    IF NEW.processing_date IS NULL THEN
        SET NEW.processing_date = CURDATE();
    END IF;
    
    IF NEW.processing_timestamp IS NULL THEN
        SET NEW.processing_timestamp = NOW();
    END IF;
    
END //

-- Trigger for Performance Assessment validation
CREATE TRIGGER trg_performance_validation
    BEFORE INSERT ON PERFORMANCE_ASSESSMENT
    FOR EACH ROW
BEGIN
    -- Validate score ranges
    IF NEW.overall_score < 1.0 OR NEW.overall_score > 5.0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Overall score must be between 1.0 and 5.0';
    END IF;
    
    IF NEW.technical_expertise < 1.0 OR NEW.technical_expertise > 5.0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Technical expertise score must be between 1.0 and 5.0';
    END IF;
    
    IF NEW.communication_ability < 1.0 OR NEW.communication_ability > 5.0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Communication ability score must be between 1.0 and 5.0';
    END IF;
    
    IF NEW.leadership_skills < 1.0 OR NEW.leadership_skills > 5.0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Leadership skills score must be between 1.0 and 5.0';
    END IF;
    
    IF NEW.collaboration_skills < 1.0 OR NEW.collaboration_skills > 5.0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Collaboration skills score must be between 1.0 and 5.0';
    END IF;
    
    IF NEW.work_efficiency < 1.0 OR NEW.work_efficiency > 5.0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Work efficiency score must be between 1.0 and 5.0';
    END IF;
    
    IF NEW.attendance_rating < 1.0 OR NEW.attendance_rating > 5.0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Attendance rating must be between 1.0 and 5.0';
    END IF;
    
    IF NEW.goal_achievement_score < 1.0 OR NEW.goal_achievement_score > 5.0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Goal achievement score must be between 1.0 and 5.0';
    END IF;
    
    IF NEW.innovation_score < 1.0 OR NEW.innovation_score > 5.0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Innovation score must be between 1.0 and 5.0';
    END IF;
    
    IF NEW.customer_focus_score < 1.0 OR NEW.customer_focus_score > 5.0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer focus score must be between 1.0 and 5.0';
    END IF;
    
    -- Set assessment date if not provided
    IF NEW.assessment_date IS NULL THEN
        SET NEW.assessment_date = CURDATE();
    END IF;
    
    -- Set next review date if not provided
    IF NEW.next_review_date IS NULL THEN
        SET NEW.next_review_date = DATE_ADD(CURDATE(), INTERVAL 6 MONTH);
    END IF;
    
END //

-- Trigger for Benefits Enrollment validation
CREATE TRIGGER trg_benefits_validation
    BEFORE INSERT ON CORPORATE_BENEFITS
    FOR EACH ROW
BEGIN
    DECLARE v_benefit_available BOOLEAN;
    DECLARE v_staff_status VARCHAR(20);
    
    -- Check if benefit is available
    SELECT is_available INTO v_benefit_available
    FROM BENEFITS_CATALOG
    WHERE benefit_id = NEW.benefit_id;
    
    IF v_benefit_available IS NULL OR v_benefit_available = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot enroll in unavailable benefit package';
    END IF;
    
    -- Check if staff is active
    SELECT work_status INTO v_staff_status
    FROM STAFF_PROFILES
    WHERE staff_id = NEW.staff_id;
    
    IF v_staff_status != 'Active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot enroll inactive staff member in benefits';
    END IF;
    
    -- Set default values
    IF NEW.enrollment_date IS NULL THEN
        SET NEW.enrollment_date = CURDATE();
    END IF;
    
    IF NEW.coverage_start_date IS NULL THEN
        SET NEW.coverage_start_date = CURDATE();
    END IF;
    
    IF NEW.enrollment_status IS NULL THEN
        SET NEW.enrollment_status = 'Active';
    END IF;
    
END //

-- =====================================================
-- BUSINESS LOGIC TRIGGERS
-- =====================================================

-- Trigger for automatic attendance balance calculation
CREATE TRIGGER trg_attendance_balance_calc
    AFTER UPDATE ON ATTENDANCE_MANAGEMENT
    FOR EACH ROW
BEGIN
    -- Only process approved leaves
    IF NEW.approval_status = 'Approved' AND OLD.approval_status != 'Approved' THEN
        -- Update leave balance
        UPDATE LEAVE_BALANCES 
        SET used_leave = used_leave + NEW.total_leave_days,
            remaining_balance = total_entitlement - (used_leave + NEW.total_leave_days),
            updated_at = NOW()
        WHERE staff_id = NEW.staff_id 
        AND leave_type = NEW.leave_category 
        AND fiscal_year = YEAR(CURDATE());
        
        -- Update staff status if long leave
        IF NEW.total_leave_days > 30 THEN
            UPDATE STAFF_PROFILES
            SET work_status = 'On Leave',
                last_modified = NOW()
            WHERE staff_id = NEW.staff_id;
        END IF;
        
        -- Log attendance approval
        INSERT INTO SYSTEM_AUDIT (
            table_name, operation_type, record_identifier,
            new_values, modified_by_user, modification_timestamp
        ) VALUES (
            'ATTENDANCE_MANAGEMENT',
            'UPDATE',
            NEW.attendance_id,
            JSON_OBJECT(
                'leave_approved', NEW.leave_category,
                'total_days', NEW.total_leave_days,
                'approval_date', NEW.approval_date,
                'approved_by', NEW.approved_by_id
            ),
            USER(),
            NOW()
        );
    END IF;
END //

-- Trigger for division budget monitoring
CREATE TRIGGER trg_division_budget_monitor
    AFTER UPDATE ON DIVISION_INFO
    FOR EACH ROW
BEGIN
    -- Log budget changes
    IF OLD.financial_budget != NEW.financial_budget THEN
        INSERT INTO SYSTEM_AUDIT (
            table_name, operation_type, record_identifier,
            previous_values, new_values, modified_by_user, modification_timestamp
        ) VALUES (
            'DIVISION_INFO',
            'UPDATE',
            NEW.division_id,
            JSON_OBJECT(
                'budget', OLD.financial_budget,
                'division_name', OLD.division_name
            ),
            JSON_OBJECT(
                'budget', NEW.financial_budget,
                'division_name', NEW.division_name,
                'budget_change', NEW.financial_budget - OLD.financial_budget,
                'change_percentage', ((NEW.financial_budget - OLD.financial_budget) / OLD.financial_budget) * 100
            ),
            USER(),
            NOW()
        );
        
        -- Alert if budget is significantly reduced
        IF NEW.financial_budget < OLD.financial_budget * 0.8 THEN
            INSERT INTO NOTIFICATIONS (
                user_id, notification_type, title, message, priority
            ) VALUES (
                1, 'System', 'Budget Alert', 
                CONCAT('Division ', NEW.division_name, ' budget reduced by more than 20%'),
                'High'
            );
        END IF;
    END IF;
END //

-- =====================================================
-- AUDIT UTILITY FUNCTIONS
-- =====================================================

-- Function to generate audit report
CREATE PROCEDURE generate_audit_report(
    IN p_start_date DATE,
    IN p_end_date DATE,
    IN p_table_name VARCHAR(50) DEFAULT NULL,
    IN p_operation_type VARCHAR(10) DEFAULT NULL
)
BEGIN
    SELECT 
        audit_id,
        table_name,
        operation_type,
        record_identifier,
        previous_values,
        new_values,
        modified_by_user,
        DATE_FORMAT(modification_timestamp, '%Y-%m-%d %H:%i:%s') as modification_time,
        ip_address,
        session_identifier,
        user_agent
    FROM SYSTEM_AUDIT
    WHERE modification_timestamp BETWEEN p_start_date AND p_end_date
    AND (p_table_name IS NULL OR table_name = p_table_name)
    AND (p_operation_type IS NULL OR operation_type = p_operation_type)
    ORDER BY modification_timestamp DESC;
    
    -- Summary statistics
    SELECT 
        COUNT(*) as total_audit_records,
        COUNT(DISTINCT table_name) as tables_affected,
        COUNT(DISTINCT modified_by_user) as users_modified,
        COUNT(DISTINCT DATE(modification_timestamp)) as days_with_activity
    FROM SYSTEM_AUDIT
    WHERE modification_timestamp BETWEEN p_start_date AND p_end_date
    AND (p_table_name IS NULL OR table_name = p_table_name)
    AND (p_operation_type IS NULL OR operation_type = p_operation_type);
    
END //

-- Procedure to clean old audit records
CREATE PROCEDURE cleanup_old_audit_records(
    IN p_days_to_keep INT DEFAULT 365
)
BEGIN
    DECLARE v_deleted_count INT;
    
    DELETE FROM SYSTEM_AUDIT
    WHERE modification_timestamp < DATE_SUB(NOW(), INTERVAL p_days_to_keep DAY);
    
    SET v_deleted_count = ROW_COUNT();
    
    SELECT CONCAT('Deleted ', v_deleted_count, ' old audit records') AS message;
    
END //

-- Procedure to set audit context variables
CREATE PROCEDURE set_audit_context(
    IN p_ip_address VARCHAR(45),
    IN p_session_id VARCHAR(100)
)
BEGIN
    SET @audit_ip_address = p_ip_address;
    SET @audit_session_id = p_session_id;
    
    SELECT 'Audit context set successfully' AS message;
END //

DELIMITER ;
