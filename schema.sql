
-- Corporate Workforce Management System (CWMS) - MySQL Version
-- Enhanced Database Schema with Advanced Features

-- Create database
CREATE DATABASE IF NOT EXISTS cwms_corporate_db;
USE cwms_corporate_db;

-- Drop existing objects if they exist
DROP TABLE IF EXISTS SYSTEM_AUDIT;
DROP TABLE IF EXISTS PAYROLL_PROCESSING;
DROP TABLE IF EXISTS ATTENDANCE_MANAGEMENT;
DROP TABLE IF EXISTS CORPORATE_BENEFITS;
DROP TABLE IF EXISTS PERFORMANCE_ASSESSMENT;
DROP TABLE IF EXISTS REMUNERATION_STRUCTURE;
DROP TABLE IF EXISTS STAFF_PROFILES;
DROP TABLE IF EXISTS DIVISION_INFO;
DROP TABLE IF EXISTS BENEFITS_CATALOG;
DROP TABLE IF EXISTS USER_ACCOUNTS;
DROP TABLE IF EXISTS USER_ROLES;
DROP TABLE IF EXISTS ROLE_PERMISSIONS;
DROP TABLE IF EXISTS NOTIFICATIONS;
DROP TABLE IF EXISTS DOCUMENT_MANAGEMENT;
DROP TABLE IF EXISTS TRAINING_RECORDS;
DROP TABLE IF EXISTS PROJECT_ASSIGNMENTS;
DROP TABLE IF EXISTS LEAVE_BALANCES;

-- User Roles and Permissions System
CREATE TABLE USER_ROLES (
    role_id INT PRIMARY KEY AUTO_INCREMENT,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    role_description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE ROLE_PERMISSIONS (
    permission_id INT PRIMARY KEY AUTO_INCREMENT,
    role_id INT,
    permission_name VARCHAR(100) NOT NULL,
    permission_description TEXT,
    table_name VARCHAR(50),
    operation_type ENUM('SELECT', 'INSERT', 'UPDATE', 'DELETE', 'ALL'),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (role_id) REFERENCES USER_ROLES(role_id) ON DELETE CASCADE
);

CREATE TABLE USER_ACCOUNTS (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role_id INT,
    staff_id INT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP NULL,
    failed_login_attempts INT DEFAULT 0,
    account_locked BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (role_id) REFERENCES USER_ROLES(role_id),
    FOREIGN KEY (staff_id) REFERENCES STAFF_PROFILES(staff_id) ON DELETE SET NULL
);

-- Core Staff Information with Enhanced Fields
CREATE TABLE STAFF_PROFILES (
    staff_id INT PRIMARY KEY AUTO_INCREMENT,
    employee_number VARCHAR(20) UNIQUE NOT NULL,
    given_name VARCHAR(25) NOT NULL,
    family_name VARCHAR(25) NOT NULL,
    contact_email VARCHAR(50) UNIQUE NOT NULL,
    mobile_number VARCHAR(15),
    birth_date DATE,
    gender_identity ENUM('Male', 'Female', 'Other', 'Prefer not to say'),
    employment_start_date DATE NOT NULL,
    separation_date DATE NULL,
    work_status ENUM('Active', 'Inactive', 'Terminated', 'On Leave', 'Suspended', 'Probation') DEFAULT 'Active',
    employment_type ENUM('Full-time', 'Part-time', 'Contract', 'Temporary', 'Intern', 'Consultant') DEFAULT 'Full-time',
    division_id INT,
    job_title VARCHAR(50),
    job_level ENUM('Entry', 'Junior', 'Mid-level', 'Senior', 'Lead', 'Manager', 'Director', 'Executive') DEFAULT 'Mid-level',
    supervisor_id INT NULL,
    office_location VARCHAR(50),
    remote_work_eligible BOOLEAN DEFAULT FALSE,
    emergency_contact_name VARCHAR(100),
    emergency_contact_phone VARCHAR(15),
    emergency_contact_relationship VARCHAR(50),
    skills TEXT,
    certifications TEXT,
    record_created TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_modified TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_employee_number (employee_number),
    INDEX idx_contact_email (contact_email),
    INDEX idx_division_id (division_id),
    INDEX idx_work_status (work_status),
    INDEX idx_employment_type (employment_type)
);

-- Enhanced Division Management
CREATE TABLE DIVISION_INFO (
    division_id INT PRIMARY KEY AUTO_INCREMENT,
    division_name VARCHAR(50) NOT NULL,
    division_code VARCHAR(10) UNIQUE NOT NULL,
    division_head_id INT NULL,
    parent_division_id INT NULL,
    financial_budget DECIMAL(15,2) DEFAULT 0.00,
    office_location VARCHAR(100),
    division_description TEXT,
    division_type ENUM('Core Business', 'Support Function', 'Research & Development', 'Sales & Marketing', 'Operations') DEFAULT 'Core Business',
    is_active BOOLEAN DEFAULT TRUE,
    creation_date DATE DEFAULT (CURDATE()),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_division_id) REFERENCES DIVISION_INFO(division_id) ON DELETE SET NULL,
    INDEX idx_division_code (division_code),
    INDEX idx_parent_division (parent_division_id)
);

-- Enhanced Remuneration Structure
CREATE TABLE REMUNERATION_STRUCTURE (
    remuneration_id INT PRIMARY KEY AUTO_INCREMENT,
    staff_id INT NOT NULL,
    base_compensation DECIMAL(10,2) NOT NULL,
    performance_incentive DECIMAL(8,2) DEFAULT 0.00,
    accommodation_allowance DECIMAL(8,2) DEFAULT 0.00,
    travel_allowance DECIMAL(6,2) DEFAULT 0.00,
    meal_allowance DECIMAL(6,2) DEFAULT 0.00,
    special_allowance DECIMAL(8,2) DEFAULT 0.00,
    remote_work_allowance DECIMAL(6,2) DEFAULT 0.00,
    performance_bonus DECIMAL(8,2) DEFAULT 0.00,
    effective_from_date DATE NOT NULL,
    effective_to_date DATE NULL,
    employment_category ENUM('Regular', 'Contract', 'Temporary', 'Intern', 'Consultant') DEFAULT 'Regular',
    currency_code VARCHAR(3) DEFAULT 'USD',
    created_by_user VARCHAR(50),
    approval_status ENUM('Pending', 'Approved', 'Rejected') DEFAULT 'Pending',
    approved_by INT NULL,
    approval_date DATE NULL,
    approval_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (staff_id) REFERENCES STAFF_PROFILES(staff_id) ON DELETE CASCADE,
    FOREIGN KEY (approved_by) REFERENCES STAFF_PROFILES(staff_id) ON DELETE SET NULL,
    INDEX idx_staff_id (staff_id),
    INDEX idx_effective_dates (effective_from_date, effective_to_date),
    INDEX idx_approval_status (approval_status)
);

-- Enhanced Performance Management System
CREATE TABLE PERFORMANCE_ASSESSMENT (
    assessment_id INT PRIMARY KEY AUTO_INCREMENT,
    staff_id INT NOT NULL,
    review_period VARCHAR(20) NOT NULL,
    assessment_date DATE NOT NULL,
    overall_score DECIMAL(3,1) CHECK (overall_score BETWEEN 1.0 AND 5.0),
    technical_expertise DECIMAL(3,1) CHECK (technical_expertise BETWEEN 1.0 AND 5.0),
    communication_ability DECIMAL(3,1) CHECK (communication_ability BETWEEN 1.0 AND 5.0),
    leadership_skills DECIMAL(3,1) CHECK (leadership_skills BETWEEN 1.0 AND 5.0),
    collaboration_skills DECIMAL(3,1) CHECK (collaboration_skills BETWEEN 1.0 AND 5.0),
    work_efficiency DECIMAL(3,1) CHECK (work_efficiency BETWEEN 1.0 AND 5.0),
    attendance_rating DECIMAL(3,1) CHECK (attendance_rating BETWEEN 1.0 AND 5.0),
    goal_achievement_score DECIMAL(3,1) CHECK (goal_achievement_score BETWEEN 1.0 AND 5.0),
    innovation_score DECIMAL(3,1) CHECK (innovation_score BETWEEN 1.0 AND 5.0),
    customer_focus_score DECIMAL(3,1) CHECK (customer_focus_score BETWEEN 1.0 AND 5.0),
    assessor_id INT,
    assessment_notes TEXT,
    goals_for_next_period TEXT,
    development_plan TEXT,
    next_review_date DATE,
    assessment_status ENUM('Draft', 'Submitted', 'Reviewed', 'Approved', 'Completed') DEFAULT 'Draft',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (staff_id) REFERENCES STAFF_PROFILES(staff_id) ON DELETE CASCADE,
    FOREIGN KEY (assessor_id) REFERENCES STAFF_PROFILES(staff_id) ON DELETE SET NULL,
    INDEX idx_staff_id (staff_id),
    INDEX idx_review_period (review_period),
    INDEX idx_assessment_date (assessment_date)
);

-- Enhanced Benefits Management
CREATE TABLE BENEFITS_CATALOG (
    benefit_id INT PRIMARY KEY AUTO_INCREMENT,
    benefit_name VARCHAR(50) NOT NULL,
    benefit_category ENUM('Health', 'Dental', 'Vision', 'Life Insurance', 'Retirement', 'Education', 'Transportation', 'Wellness', 'Childcare', 'Other') NOT NULL,
    benefit_description TEXT,
    coverage_limit DECIMAL(10,2),
    employee_share DECIMAL(6,2),
    employer_share DECIMAL(6,2),
    is_available BOOLEAN DEFAULT TRUE,
    effective_from_date DATE,
    effective_to_date DATE NULL,
    waiting_period_days INT DEFAULT 0,
    max_dependents INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_benefit_category (benefit_category),
    INDEX idx_is_available (is_available)
);

CREATE TABLE CORPORATE_BENEFITS (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    staff_id INT NOT NULL,
    benefit_id INT NOT NULL,
    enrollment_date DATE NOT NULL,
    coverage_start_date DATE,
    coverage_end_date DATE NULL,
    dependent_count INT DEFAULT 0,
    monthly_premium_amount DECIMAL(8,2),
    enrollment_status ENUM('Active', 'Inactive', 'Pending', 'Terminated', 'Suspended') DEFAULT 'Active',
    cancellation_reason TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (staff_id) REFERENCES STAFF_PROFILES(staff_id) ON DELETE CASCADE,
    FOREIGN KEY (benefit_id) REFERENCES BENEFITS_CATALOG(benefit_id) ON DELETE CASCADE,
    INDEX idx_staff_id (staff_id),
    INDEX idx_benefit_id (benefit_id),
    INDEX idx_enrollment_status (enrollment_status)
);

-- Enhanced Attendance Management
CREATE TABLE ATTENDANCE_MANAGEMENT (
    attendance_id INT PRIMARY KEY AUTO_INCREMENT,
    staff_id INT NOT NULL,
    leave_category ENUM('Annual', 'Sick', 'Personal', 'Maternity', 'Paternity', 'Bereavement', 'Unpaid', 'Study', 'Jury Duty', 'Military', 'Other') NOT NULL,
    leave_start_date DATE NOT NULL,
    leave_end_date DATE NOT NULL,
    total_leave_days DECIMAL(4,1) NOT NULL,
    leave_reason TEXT,
    approval_status ENUM('Pending', 'Approved', 'Rejected', 'Cancelled') DEFAULT 'Pending',
    approved_by_id INT NULL,
    approval_date DATE NULL,
    approval_notes TEXT,
    rejection_reason TEXT,
    emergency_contact_during_leave VARCHAR(100),
    handover_notes TEXT,
    record_created TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (staff_id) REFERENCES STAFF_PROFILES(staff_id) ON DELETE CASCADE,
    FOREIGN KEY (approved_by_id) REFERENCES STAFF_PROFILES(staff_id) ON DELETE SET NULL,
    INDEX idx_staff_id (staff_id),
    INDEX idx_leave_dates (leave_start_date, leave_end_date),
    INDEX idx_approval_status (approval_status)
);

-- Leave Balance Tracking
CREATE TABLE LEAVE_BALANCES (
    balance_id INT PRIMARY KEY AUTO_INCREMENT,
    staff_id INT NOT NULL,
    leave_type ENUM('Annual', 'Sick', 'Personal', 'Maternity', 'Paternity', 'Study') NOT NULL,
    fiscal_year INT NOT NULL,
    total_entitlement DECIMAL(4,1) DEFAULT 0.0,
    used_leave DECIMAL(4,1) DEFAULT 0.0,
    remaining_balance DECIMAL(4,1) DEFAULT 0.0,
    carried_over DECIMAL(4,1) DEFAULT 0.0,
    expires_date DATE NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (staff_id) REFERENCES STAFF_PROFILES(staff_id) ON DELETE CASCADE,
    UNIQUE KEY unique_staff_leave_year (staff_id, leave_type, fiscal_year),
    INDEX idx_staff_id (staff_id),
    INDEX idx_fiscal_year (fiscal_year)
);

-- Enhanced Payroll Processing
CREATE TABLE PAYROLL_PROCESSING (
    payroll_id INT PRIMARY KEY AUTO_INCREMENT,
    staff_id INT NOT NULL,
    payroll_period VARCHAR(20) NOT NULL,
    processing_date DATE NOT NULL,
    gross_earnings DECIMAL(10,2) NOT NULL,
    base_earnings DECIMAL(10,2) NOT NULL,
    total_allowances DECIMAL(8,2) DEFAULT 0.00,
    total_deductions DECIMAL(8,2) DEFAULT 0.00,
    net_earnings DECIMAL(10,2) NOT NULL,
    bonus_amount DECIMAL(8,2) DEFAULT 0.00,
    overtime_earnings DECIMAL(8,2) DEFAULT 0.00,
    tax_deduction DECIMAL(8,2) DEFAULT 0.00,
    social_security_contribution DECIMAL(6,2) DEFAULT 0.00,
    health_insurance_deduction DECIMAL(6,2) DEFAULT 0.00,
    retirement_contribution DECIMAL(6,2) DEFAULT 0.00,
    other_deductions DECIMAL(8,2) DEFAULT 0.00,
    payment_method ENUM('Bank Transfer', 'Check', 'Cash', 'Digital Wallet') DEFAULT 'Bank Transfer',
    bank_account_number VARCHAR(20),
    processing_status ENUM('Pending', 'Processed', 'Failed', 'Cancelled', 'Reversed') DEFAULT 'Pending',
    processed_by_user VARCHAR(50),
    processing_timestamp TIMESTAMP NULL,
    reversal_reason TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (staff_id) REFERENCES STAFF_PROFILES(staff_id) ON DELETE CASCADE,
    INDEX idx_staff_id (staff_id),
    INDEX idx_payroll_period (payroll_period),
    INDEX idx_processing_date (processing_date),
    INDEX idx_processing_status (processing_status)
);

-- Document Management System
CREATE TABLE DOCUMENT_MANAGEMENT (
    document_id INT PRIMARY KEY AUTO_INCREMENT,
    staff_id INT NOT NULL,
    document_type ENUM('Contract', 'ID Card', 'Certificate', 'Performance Review', 'Disciplinary Notice', 'Training Certificate', 'Other') NOT NULL,
    document_title VARCHAR(200) NOT NULL,
    document_description TEXT,
    file_path VARCHAR(500),
    file_size BIGINT,
    file_type VARCHAR(50),
    upload_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expiry_date DATE NULL,
    is_required BOOLEAN DEFAULT FALSE,
    uploaded_by INT,
    document_status ENUM('Active', 'Expired', 'Archived', 'Deleted') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (staff_id) REFERENCES STAFF_PROFILES(staff_id) ON DELETE CASCADE,
    FOREIGN KEY (uploaded_by) REFERENCES STAFF_PROFILES(staff_id) ON DELETE SET NULL,
    INDEX idx_staff_id (staff_id),
    INDEX idx_document_type (document_type),
    INDEX idx_expiry_date (expiry_date)
);

-- Training Records Management
CREATE TABLE TRAINING_RECORDS (
    training_id INT PRIMARY KEY AUTO_INCREMENT,
    staff_id INT NOT NULL,
    training_name VARCHAR(200) NOT NULL,
    training_type ENUM('Mandatory', 'Optional', 'Certification', 'Skill Development', 'Compliance', 'Leadership') NOT NULL,
    training_provider VARCHAR(100),
    training_start_date DATE,
    training_end_date DATE,
    training_duration_hours DECIMAL(5,2),
    training_cost DECIMAL(8,2),
    training_status ENUM('Scheduled', 'In Progress', 'Completed', 'Cancelled', 'Failed') DEFAULT 'Scheduled',
    completion_date DATE NULL,
    score_percentage DECIMAL(5,2) NULL,
    certificate_issued BOOLEAN DEFAULT FALSE,
    certificate_expiry_date DATE NULL,
    training_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (staff_id) REFERENCES STAFF_PROFILES(staff_id) ON DELETE CASCADE,
    INDEX idx_staff_id (staff_id),
    INDEX idx_training_type (training_type),
    INDEX idx_training_status (training_status)
);

-- Project Assignment Management
CREATE TABLE PROJECT_ASSIGNMENTS (
    assignment_id INT PRIMARY KEY AUTO_INCREMENT,
    staff_id INT NOT NULL,
    project_name VARCHAR(200) NOT NULL,
    project_code VARCHAR(50),
    role_in_project VARCHAR(100),
    assignment_start_date DATE NOT NULL,
    assignment_end_date DATE NULL,
    allocation_percentage DECIMAL(5,2) DEFAULT 100.00,
    project_manager_id INT NULL,
    project_status ENUM('Active', 'Completed', 'On Hold', 'Cancelled') DEFAULT 'Active',
    assignment_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (staff_id) REFERENCES STAFF_PROFILES(staff_id) ON DELETE CASCADE,
    FOREIGN KEY (project_manager_id) REFERENCES STAFF_PROFILES(staff_id) ON DELETE SET NULL,
    INDEX idx_staff_id (staff_id),
    INDEX idx_project_code (project_code),
    INDEX idx_project_status (project_status)
);

-- Notification System
CREATE TABLE NOTIFICATIONS (
    notification_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    notification_type ENUM('System', 'Payroll', 'Performance', 'Leave', 'Training', 'Document', 'General') NOT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    priority ENUM('Low', 'Medium', 'High', 'Urgent') DEFAULT 'Medium',
    notification_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    read_date TIMESTAMP NULL,
    action_url VARCHAR(500) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES USER_ACCOUNTS(user_id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_notification_type (notification_type),
    INDEX idx_is_read (is_read),
    INDEX idx_priority (priority)
);

-- Comprehensive Audit System
CREATE TABLE SYSTEM_AUDIT (
    audit_id INT PRIMARY KEY AUTO_INCREMENT,
    table_name VARCHAR(50) NOT NULL,
    operation_type ENUM('INSERT', 'UPDATE', 'DELETE', 'SELECT') NOT NULL,
    record_identifier VARCHAR(20),
    previous_values JSON NULL,
    new_values JSON NULL,
    modified_by_user VARCHAR(50),
    modification_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45),
    session_identifier VARCHAR(100),
    user_agent TEXT,
    affected_rows INT DEFAULT 1,
    INDEX idx_table_name (table_name),
    INDEX idx_operation_type (operation_type),
    INDEX idx_modification_timestamp (modification_timestamp),
    INDEX idx_modified_by_user (modified_by_user)
);

-- Create indexes for better performance
CREATE INDEX idx_staff_division ON STAFF_PROFILES(division_id, work_status);
CREATE INDEX idx_remuneration_staff ON REMUNERATION_STRUCTURE(staff_id, effective_from_date);
CREATE INDEX idx_performance_staff ON PERFORMANCE_ASSESSMENT(staff_id, assessment_date);
CREATE INDEX idx_benefits_staff ON CORPORATE_BENEFITS(staff_id, enrollment_status);
CREATE INDEX idx_attendance_staff ON ATTENDANCE_MANAGEMENT(staff_id, leave_start_date);
CREATE INDEX idx_payroll_staff ON PAYROLL_PROCESSING(staff_id, payroll_period);
CREATE INDEX idx_audit_timestamp ON SYSTEM_AUDIT(modification_timestamp, table_name);
