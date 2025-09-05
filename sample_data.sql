-- Corporate Workforce Management System (CWMS) - MySQL Version
-- Sample Data Insertion

USE cwms_corporate_db;

-- Insert default roles
INSERT INTO USER_ROLES (role_name, role_description) VALUES
('System Administrator', 'Full system access and configuration'),
('Human Capital Manager', 'HR operations and staff management'),
('Financial Administrator', 'Payroll and financial operations'),
('Division Manager', 'Division-specific operations and reporting'),
('Staff Member', 'Personal information and basic operations'),
('Auditor', 'Read-only access for compliance and auditing');

-- Insert role permissions
INSERT INTO ROLE_PERMISSIONS (role_id, permission_name, permission_description, table_name, operation_type) VALUES
-- System Administrator permissions
(1, 'Full System Access', 'Complete access to all system functions', NULL, 'ALL'),

-- Human Capital Manager permissions
(2, 'Staff Management', 'Full access to staff profiles and HR operations', 'STAFF_PROFILES', 'ALL'),
(2, 'Performance Management', 'Access to performance assessments and reviews', 'PERFORMANCE_ASSESSMENT', 'ALL'),
(2, 'Division Management', 'Access to division information and structure', 'DIVISION_INFO', 'ALL'),
(2, 'Training Management', 'Access to training records and planning', 'TRAINING_RECORDS', 'ALL'),
(2, 'Document Management', 'Access to staff documents and records', 'DOCUMENT_MANAGEMENT', 'ALL'),

-- Financial Administrator permissions
(3, 'Payroll Management', 'Full access to payroll processing and financial data', 'PAYROLL_PROCESSING', 'ALL'),
(3, 'Remuneration Management', 'Access to compensation and benefits structure', 'REMUNERATION_STRUCTURE', 'ALL'),
(3, 'Benefits Administration', 'Access to benefits catalog and enrollments', 'BENEFITS_CATALOG', 'ALL'),
(3, 'Financial Reporting', 'Access to financial analytics and reporting', 'PAYROLL_PROCESSING', 'SELECT'),

-- Division Manager permissions
(4, 'Division Staff View', 'View staff within their division', 'STAFF_PROFILES', 'SELECT'),
(4, 'Division Performance', 'View performance data for division staff', 'PERFORMANCE_ASSESSMENT', 'SELECT'),
(4, 'Division Budget', 'View division budget and financial information', 'DIVISION_INFO', 'SELECT'),

-- Staff Member permissions
(5, 'Personal Information', 'View and update own personal information', 'STAFF_PROFILES', 'SELECT'),
(5, 'Own Performance', 'View own performance assessments', 'PERFORMANCE_ASSESSMENT', 'SELECT'),
(5, 'Own Payroll', 'View own payroll information', 'PAYROLL_PROCESSING', 'SELECT'),
(5, 'Own Benefits', 'View own benefits and enrollments', 'CORPORATE_BENEFITS', 'SELECT'),
(5, 'Own Documents', 'View own documents and records', 'DOCUMENT_MANAGEMENT', 'SELECT'),

-- Auditor permissions
(6, 'Read-Only Access', 'Read-only access to all system data for auditing', NULL, 'SELECT');

-- Insert sample divisions
INSERT INTO DIVISION_INFO (division_name, division_code, division_description, division_type, financial_budget, office_location) VALUES
('Technology Solutions', 'TECH', 'Technology and Software Development Division', 'Core Business', 750000.00, 'Corporate Headquarters'),
('Human Capital Management', 'HCM', 'Human Resources and Talent Management', 'Support Function', 350000.00, 'Corporate Headquarters'),
('Financial Operations', 'FIN', 'Financial Management and Accounting Operations', 'Support Function', 450000.00, 'Corporate Headquarters'),
('Business Development', 'BD', 'Business Development and Sales Operations', 'Core Business', 400000.00, 'Regional Office'),
('Operations Management', 'OPS', 'Business Operations and Support Services', 'Core Business', 600000.00, 'Corporate Headquarters'),
('Research & Development', 'R&D', 'Innovation and Product Development', 'Research & Development', 800000.00, 'Innovation Center'),
('Sales & Marketing', 'SALES', 'Sales Operations and Marketing Activities', 'Sales & Marketing', 550000.00, 'Regional Office'),
('Customer Support', 'SUPPORT', 'Customer Service and Technical Support', 'Support Function', 300000.00, 'Corporate Headquarters');

-- Insert sample staff profiles
INSERT INTO STAFF_PROFILES (employee_number, given_name, family_name, contact_email, mobile_number, birth_date, gender_identity, employment_start_date, division_id, job_title, job_level, employment_type, office_location, remote_work_eligible, emergency_contact_name, emergency_contact_phone, emergency_contact_relationship, skills, certifications) VALUES
('EMP001', 'Isabella', 'Rodriguez', 'isabella.rodriguez@corporate.com', '+1-555-0201', '1988-07-20', 'Female', '2021-04-15', 1, 'Senior Software Architect', 'Senior', 'Full-time', 'Corporate Headquarters', TRUE, 'Carlos Rodriguez', '+1-555-8888', 'Spouse', 'Java, Python, AWS, Microservices, System Design', 'AWS Solutions Architect, Oracle Certified Professional'),
('EMP002', 'James', 'Thompson', 'james.thompson@corporate.com', '+1-555-0202', '1985-11-15', 'Male', '2020-09-10', 2, 'HR Director', 'Manager', 'Full-time', 'Corporate Headquarters', FALSE, 'Sarah Thompson', '+1-555-8887', 'Spouse', 'HR Management, Talent Acquisition, Employee Relations, HRIS', 'SHRM-SCP, PHR'),
('EMP003', 'Sophia', 'Anderson', 'sophia.anderson@corporate.com', '+1-555-0203', '1991-03-25', 'Female', '2022-02-20', 3, 'Financial Controller', 'Senior', 'Full-time', 'Corporate Headquarters', TRUE, 'Michael Anderson', '+1-555-8886', 'Father', 'Financial Analysis, Budgeting, GAAP, ERP Systems', 'CPA, CMA'),
('EMP004', 'Ethan', 'Martinez', 'ethan.martinez@corporate.com', '+1-555-0204', '1987-08-12', 'Male', '2019-12-05', 4, 'Business Development Manager', 'Manager', 'Full-time', 'Regional Office', TRUE, 'Maria Martinez', '+1-555-8885', 'Mother', 'Business Development, Sales Strategy, Client Relations, Market Analysis', 'MBA'),
('EMP005', 'Olivia', 'Garcia', 'olivia.garcia@corporate.com', '+1-555-0205', '1993-12-08', 'Female', '2023-03-01', 5, 'Operations Specialist', 'Mid-level', 'Full-time', 'Corporate Headquarters', TRUE, 'Jose Garcia', '+1-555-8884', 'Father', 'Process Improvement, Project Management, Data Analysis, Lean Six Sigma', 'PMP, Lean Six Sigma Green Belt'),
('EMP006', 'Alexander', 'Chen', 'alexander.chen@corporate.com', '+1-555-0206', '1990-06-15', 'Male', '2022-08-15', 6, 'Research Scientist', 'Senior', 'Full-time', 'Innovation Center', TRUE, 'Li Chen', '+1-555-8883', 'Spouse', 'Machine Learning, Data Science, Research Methodology, Python, R', 'PhD Computer Science'),
('EMP007', 'Emma', 'Wilson', 'emma.wilson@corporate.com', '+1-555-0207', '1989-04-22', 'Female', '2021-11-01', 1, 'Software Engineer', 'Mid-level', 'Full-time', 'Corporate Headquarters', TRUE, 'David Wilson', '+1-555-8882', 'Spouse', 'JavaScript, React, Node.js, SQL, Git', 'AWS Developer Associate'),
('EMP008', 'Noah', 'Brown', 'noah.brown@corporate.com', '+1-555-0208', '1992-09-30', 'Male', '2023-01-15', 2, 'HR Specialist', 'Junior', 'Full-time', 'Corporate Headquarters', FALSE, 'Lisa Brown', '+1-555-8881', 'Sister', 'HR Administration, Employee Onboarding, Benefits Administration', 'Bachelor in HR Management'),
('EMP009', 'Ava', 'Johnson', 'ava.johnson@corporate.com', '+1-555-0209', '1994-05-18', 'Female', '2023-06-01', 7, 'Sales Representative', 'Junior', 'Full-time', 'Regional Office', TRUE, 'Robert Johnson', '+1-555-8880', 'Father', 'Sales Techniques, CRM Systems, Customer Relationship, Communication', 'Sales Certification'),
('EMP010', 'Liam', 'Davis', 'liam.davis@corporate.com', '+1-555-0210', '1986-12-03', 'Male', '2021-03-15', 8, 'Customer Support Manager', 'Manager', 'Full-time', 'Corporate Headquarters', TRUE, 'Jennifer Davis', '+1-555-8879', 'Spouse', 'Customer Service, Team Management, Problem Solving, CRM', 'Customer Service Management');

-- Insert sample remuneration data
INSERT INTO REMUNERATION_STRUCTURE (staff_id, base_compensation, performance_incentive, accommodation_allowance, travel_allowance, meal_allowance, special_allowance, remote_work_allowance, effective_from_date, employment_category, created_by_user, approval_status) VALUES
(1, 95000.00, 7000.00, 1500.00, 400.00, 250.00, 1200.00, 200.00, '2024-01-01', 'Regular', 'SYSTEM', 'Approved'),
(2, 85000.00, 5000.00, 1200.00, 300.00, 200.00, 900.00, 0.00, '2024-01-01', 'Regular', 'SYSTEM', 'Approved'),
(3, 75000.00, 4500.00, 1000.00, 250.00, 180.00, 700.00, 150.00, '2024-01-01', 'Regular', 'SYSTEM', 'Approved'),
(4, 100000.00, 8000.00, 1800.00, 500.00, 300.00, 1500.00, 250.00, '2024-01-01', 'Regular', 'SYSTEM', 'Approved'),
(5, 65000.00, 3000.00, 800.00, 200.00, 150.00, 500.00, 100.00, '2024-01-01', 'Regular', 'SYSTEM', 'Approved'),
(6, 110000.00, 9000.00, 2000.00, 600.00, 350.00, 1800.00, 300.00, '2024-01-01', 'Regular', 'SYSTEM', 'Approved'),
(7, 75000.00, 5000.00, 1000.00, 250.00, 180.00, 800.00, 200.00, '2024-01-01', 'Regular', 'SYSTEM', 'Approved'),
(8, 55000.00, 2500.00, 600.00, 150.00, 120.00, 400.00, 0.00, '2024-01-01', 'Regular', 'SYSTEM', 'Approved'),
(9, 60000.00, 3000.00, 800.00, 200.00, 150.00, 500.00, 150.00, '2024-01-01', 'Regular', 'SYSTEM', 'Approved'),
(10, 70000.00, 4000.00, 1000.00, 250.00, 180.00, 600.00, 200.00, '2024-01-01', 'Regular', 'SYSTEM', 'Approved');

-- Insert sample benefits catalog
INSERT INTO BENEFITS_CATALOG (benefit_name, benefit_category, benefit_description, coverage_limit, employee_share, employer_share, effective_from_date, waiting_period_days, max_dependents) VALUES
('Premium Health Coverage', 'Health', 'Comprehensive health insurance including dental and vision benefits', 7500.00, 200.00, 450.00, '2024-01-01', 30, 5),
('Retirement Savings Plan', 'Retirement', 'Employer-matched retirement savings program', 15000.00, 250.00, 250.00, '2024-01-01', 0, 0),
('Life Insurance Coverage', 'Life Insurance', 'Term life insurance protection', 150000.00, 35.00, 85.00, '2024-01-01', 0, 3),
('Professional Development', 'Education', 'Tuition reimbursement for professional development', 8000.00, 0.00, 150.00, '2024-01-01', 90, 0),
('Wellness Program', 'Wellness', 'Gym membership and wellness activities', 1200.00, 50.00, 100.00, '2024-01-01', 0, 0),
('Childcare Support', 'Childcare', 'Childcare assistance and subsidies', 5000.00, 100.00, 200.00, '2024-01-01', 0, 3),
('Transportation Allowance', 'Transportation', 'Public transportation and parking benefits', 3000.00, 75.00, 75.00, '2024-01-01', 0, 0),
('Mental Health Support', 'Health', 'Mental health counseling and support services', 5000.00, 100.00, 200.00, '2024-01-01', 0, 2);

-- Insert sample leave balances
INSERT INTO LEAVE_BALANCES (staff_id, leave_type, fiscal_year, total_entitlement, used_leave, remaining_balance) VALUES
(1, 'Annual', 2024, 25.0, 5.0, 20.0),
(1, 'Sick', 2024, 15.0, 2.0, 13.0),
(2, 'Annual', 2024, 25.0, 8.0, 17.0),
(2, 'Sick', 2024, 15.0, 1.0, 14.0),
(3, 'Annual', 2024, 25.0, 12.0, 13.0),
(3, 'Sick', 2024, 15.0, 3.0, 12.0),
(4, 'Annual', 2024, 25.0, 3.0, 22.0),
(4, 'Sick', 2024, 15.0, 0.0, 15.0),
(5, 'Annual', 2024, 25.0, 15.0, 10.0),
(5, 'Sick', 2024, 15.0, 4.0, 11.0),
(6, 'Annual', 2024, 25.0, 7.0, 18.0),
(6, 'Sick', 2024, 15.0, 1.0, 14.0),
(7, 'Annual', 2024, 25.0, 10.0, 15.0),
(7, 'Sick', 2024, 15.0, 2.0, 13.0),
(8, 'Annual', 2024, 25.0, 20.0, 5.0),
(8, 'Sick', 2024, 15.0, 5.0, 10.0),
(9, 'Annual', 2024, 25.0, 8.0, 17.0),
(9, 'Sick', 2024, 15.0, 3.0, 12.0),
(10, 'Annual', 2024, 25.0, 12.0, 13.0),
(10, 'Sick', 2024, 15.0, 2.0, 13.0);

-- Insert sample performance assessments
INSERT INTO PERFORMANCE_ASSESSMENT (staff_id, review_period, assessment_date, overall_score, technical_expertise, communication_ability, leadership_skills, collaboration_skills, work_efficiency, attendance_rating, goal_achievement_score, innovation_score, customer_focus_score, assessor_id, assessment_notes, goals_for_next_period, development_plan, next_review_date, assessment_status) VALUES
(1, '2024-Q1', '2024-03-31', 4.5, 4.8, 4.2, 4.0, 4.5, 4.6, 4.8, 4.4, 4.7, 4.3, 2, 'Excellent technical skills and strong collaboration. Shows leadership potential.', 'Lead a major system redesign project, mentor junior developers', 'Advanced leadership training, system architecture certification', '2024-09-30', 'Completed'),
(2, '2024-Q1', '2024-03-31', 4.3, 4.0, 4.6, 4.5, 4.4, 4.2, 4.7, 4.3, 4.1, 4.5, 1, 'Strong HR leadership and excellent communication skills.', 'Implement new HRIS system, improve employee engagement', 'HR technology certification, advanced leadership program', '2024-09-30', 'Completed'),
(3, '2024-Q1', '2024-03-31', 4.1, 4.3, 4.0, 3.8, 4.2, 4.4, 4.5, 4.0, 3.9, 4.2, 2, 'Solid financial skills and good team collaboration.', 'Streamline financial reporting process, implement cost controls', 'Advanced financial modeling, ERP system training', '2024-09-30', 'Completed'),
(4, '2024-Q1', '2024-03-31', 4.6, 4.2, 4.7, 4.4, 4.6, 4.5, 4.8, 4.6, 4.3, 4.8, 2, 'Outstanding business development results and excellent client relations.', 'Expand into new markets, increase client portfolio', 'Advanced sales training, market analysis certification', '2024-09-30', 'Completed'),
(5, '2024-Q1', '2024-03-31', 3.9, 3.8, 4.1, 3.5, 4.0, 4.2, 4.3, 3.8, 3.7, 4.0, 2, 'Good operational skills, needs improvement in leadership.', 'Improve process efficiency by 15%, lead a process improvement project', 'Leadership training, Six Sigma certification', '2024-09-30', 'Completed');

-- Insert sample training records
INSERT INTO TRAINING_RECORDS (staff_id, training_name, training_type, training_provider, training_start_date, training_end_date, training_duration_hours, training_cost, training_status, completion_date, score_percentage, certificate_issued, training_notes) VALUES
(1, 'Advanced System Architecture', 'Skill Development', 'Tech Academy', '2024-02-15', '2024-03-15', 40.0, 2500.00, 'Completed', '2024-03-15', 92.5, TRUE, 'Excellent performance in advanced architecture concepts'),
(2, 'HR Leadership Excellence', 'Leadership', 'HR Institute', '2024-01-20', '2024-02-20', 32.0, 1800.00, 'Completed', '2024-02-20', 88.0, TRUE, 'Strong leadership potential demonstrated'),
(3, 'Advanced Financial Modeling', 'Skill Development', 'Finance Academy', '2024-03-01', '2024-04-01', 35.0, 2200.00, 'In Progress', NULL, NULL, FALSE, 'Currently in progress'),
(4, 'Strategic Sales Management', 'Leadership', 'Sales Institute', '2024-02-01', '2024-03-01', 30.0, 2000.00, 'Completed', '2024-03-01', 95.0, TRUE, 'Outstanding performance in strategic sales'),
(5, 'Lean Six Sigma Green Belt', 'Certification', 'Quality Institute', '2024-01-10', '2024-04-10', 80.0, 3500.00, 'In Progress', NULL, NULL, FALSE, 'Project phase in progress'),
(6, 'Machine Learning Fundamentals', 'Skill Development', 'Data Science Academy', '2024-03-15', '2024-04-15', 45.0, 2800.00, 'Scheduled', NULL, NULL, FALSE, 'Training scheduled for next month'),
(7, 'Advanced JavaScript Development', 'Skill Development', 'Code Academy', '2024-02-20', '2024-03-20', 25.0, 1500.00, 'Completed', '2024-03-20', 89.0, TRUE, 'Good progress in advanced JavaScript concepts'),
(8, 'HR Compliance Training', 'Compliance', 'Compliance Institute', '2024-01-15', '2024-01-20', 16.0, 800.00, 'Completed', '2024-01-20', 94.0, TRUE, 'Excellent understanding of HR compliance requirements');

-- Insert sample project assignments
INSERT INTO PROJECT_ASSIGNMENTS (staff_id, project_name, project_code, role_in_project, assignment_start_date, assignment_end_date, allocation_percentage, project_manager_id, project_status, assignment_notes) VALUES
(1, 'Customer Portal Redesign', 'CPR-2024', 'Lead Developer', '2024-01-15', '2024-06-30', 80.0, 1, 'Active', 'Leading the technical implementation of customer portal redesign'),
(2, 'Employee Engagement Initiative', 'EEI-2024', 'Project Manager', '2024-02-01', '2024-12-31', 60.0, 2, 'Active', 'Managing employee engagement and satisfaction improvement project'),
(3, 'Financial System Upgrade', 'FSU-2024', 'Financial Analyst', '2024-03-01', '2024-08-31', 70.0, 3, 'Active', 'Supporting financial system upgrade and migration'),
(4, 'Market Expansion Strategy', 'MES-2024', 'Business Developer', '2024-01-01', '2024-12-31', 90.0, 4, 'Active', 'Leading market expansion into new territories'),
(5, 'Process Optimization Project', 'POP-2024', 'Process Specialist', '2024-02-15', '2024-07-31', 75.0, 5, 'Active', 'Leading process improvement initiatives across operations'),
(6, 'AI Research Initiative', 'ARI-2024', 'Research Lead', '2024-01-01', '2024-12-31', 100.0, 6, 'Active', 'Leading artificial intelligence research and development'),
(7, 'Mobile App Development', 'MAD-2024', 'Frontend Developer', '2024-03-01', '2024-08-31', 85.0, 1, 'Active', 'Developing mobile application for customer engagement'),
(8, 'HR Process Automation', 'HPA-2024', 'HR Specialist', '2024-02-01', '2024-09-30', 65.0, 2, 'Active', 'Supporting HR process automation and digital transformation');

-- Insert sample user accounts (password hash is 'password' for demo purposes)
INSERT INTO USER_ACCOUNTS (username, email, password_hash, role_id, staff_id) VALUES
('admin', 'admin@corporate.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 1, NULL),
('isabella.rodriguez', 'isabella.rodriguez@corporate.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 2, 1),
('james.thompson', 'james.thompson@corporate.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 2, 2),
('sophia.anderson', 'sophia.anderson@corporate.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 3, 3),
('ethan.martinez', 'ethan.martinez@corporate.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 4, 4),
('olivia.garcia', 'olivia.garcia@corporate.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 5, 5),
('alexander.chen', 'alexander.chen@corporate.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 4, 6),
('emma.wilson', 'emma.wilson@corporate.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 5, 7),
('noah.brown', 'noah.brown@corporate.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 5, 8),
('ava.johnson', 'ava.johnson@corporate.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 5, 9),
('liam.davis', 'liam.davis@corporate.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 4, 10);

-- Insert sample notifications
INSERT INTO NOTIFICATIONS (user_id, notification_type, title, message, priority, action_url) VALUES
(2, 'Performance', 'Performance Review Due', 'Performance review for Q1 2024 is due for completion', 'High', '/performance/review/1'),
(3, 'Payroll', 'Payroll Processing Complete', 'Monthly payroll for March 2024 has been processed successfully', 'Medium', '/payroll/reports/march-2024'),
(4, 'Leave', 'Leave Request Approved', 'Your annual leave request for April 15-19 has been approved', 'Medium', '/leave/requests/123'),
(5, 'Training', 'Training Certificate Available', 'Your training certificate for Process Optimization is now available', 'Low', '/training/certificates/5'),
(6, 'System', 'System Maintenance Notice', 'Scheduled system maintenance on Sunday, 2:00 AM - 6:00 AM', 'Medium', '/system/maintenance'),
(7, 'Document', 'Document Expiry Reminder', 'Your professional certification expires in 30 days', 'High', '/documents/renewal/7'),
(8, 'General', 'Welcome to CWMS', 'Welcome to the Corporate Workforce Management System', 'Low', '/dashboard'),
(9, 'Performance', 'Goal Setting Reminder', 'Please set your Q2 2024 goals by end of this week', 'Medium', '/performance/goals'),
(10, 'Training', 'Mandatory Training Due', 'Compliance training must be completed by month end', 'High', '/training/compliance');

-- Insert sample documents
INSERT INTO DOCUMENT_MANAGEMENT (staff_id, document_type, document_title, document_description, file_path, file_size, file_type, expiry_date, is_required, uploaded_by, document_status) VALUES
(1, 'Contract', 'Employment Contract - Isabella Rodriguez', 'Standard employment contract for senior software architect', '/documents/contracts/emp001_contract.pdf', 245760, 'PDF', '2026-04-15', TRUE, 2, 'Active'),
(2, 'Certificate', 'SHRM-SCP Certification', 'Senior Certified Professional in Human Resources', '/documents/certificates/emp002_shrm_scp.pdf', 189440, 'PDF', '2026-11-15', TRUE, 2, 'Active'),
(3, 'Certificate', 'CPA License', 'Certified Public Accountant License', '/documents/certificates/emp003_cpa.pdf', 156672, 'PDF', '2025-03-25', TRUE, 2, 'Active'),
(4, 'Certificate', 'MBA Degree', 'Master of Business Administration Degree', '/documents/certificates/emp004_mba.pdf', 321536, 'PDF', NULL, FALSE, 2, 'Active'),
(5, 'Certificate', 'PMP Certification', 'Project Management Professional Certification', '/documents/certificates/emp005_pmp.pdf', 198656, 'PDF', '2026-12-03', TRUE, 2, 'Active'),
(6, 'Certificate', 'PhD Certificate', 'Doctor of Philosophy in Computer Science', '/documents/certificates/emp006_phd.pdf', 287744, 'PDF', NULL, FALSE, 2, 'Active'),
(7, 'Certificate', 'AWS Developer Associate', 'Amazon Web Services Developer Associate', '/documents/certificates/emp007_aws.pdf', 178944, 'PDF', '2025-04-22', TRUE, 2, 'Active'),
(8, 'Certificate', 'HR Management Degree', 'Bachelor of Science in Human Resource Management', '/documents/certificates/emp008_bs_hr.pdf', 298496, 'PDF', NULL, FALSE, 2, 'Active');

COMMIT;
