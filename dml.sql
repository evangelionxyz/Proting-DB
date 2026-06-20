-- Sample DML for the new Career Plan and Succession Planning System schema
--
-- Notes:
-- 1. This script assumes the tables in ddl.sql already exist.
-- 2. It uses natural-key subqueries so it is easier to understand and safer than hard-coded IDs.
-- 3. The data demonstrates that HR staff and managers are also employees and can have career plans.

-- ==========================================
-- 1. Master data
-- ==========================================

INSERT INTO system_role (role_code, role_name) VALUES
('EMPLOYEE', 'Employee'),
('MANAGER', 'Manager'),
('HR_ADMIN', 'HR Administrator');

INSERT INTO job_role (role_name, role_category, description) VALUES
('Junior Software Engineer', 'ENGINEERING', 'Entry-level software engineer role'),
('Software Engineer', 'ENGINEERING', 'Mid-level software engineer role'),
('Senior Software Engineer', 'ENGINEERING', 'Senior individual contributor engineering role'),
('Tech Lead', 'ENGINEERING', 'Engineering team technical lead'),
('Engineering Manager', 'ENGINEERING', 'Manager role for engineering team'),
('Junior Data Analyst', 'DATA', 'Entry-level data analyst role'),
('Data Analyst', 'DATA', 'Mid-level data analyst role'),
('Senior Data Analyst', 'DATA', 'Senior data analyst role'),
('Data Science Lead', 'DATA', 'Lead role for data science and analytics'),
('Data Analytics Manager', 'DATA', 'Manager role for data and analytics team'),
('Associate PM', 'PRODUCT', 'Entry-level product manager role'),
('Product Manager', 'PRODUCT', 'Mid-level product manager role'),
('Senior PM', 'PRODUCT', 'Senior product manager role'),
('Head of Product', 'PRODUCT', 'Leadership role for product organization'),
('HR Administrator', 'HR', 'Operational HR administrator role'),
('HR Manager', 'HR', 'Manager role for HR function');

INSERT INTO skill (skill_name, description) VALUES
('PostgreSQL', 'Database design and SQL query skill'),
('Python', 'Programming with Python'),
('JavaScript', 'Programming with JavaScript'),
('React.js', 'Frontend application development with React'),
('Data Analysis', 'Data preparation, reporting, and analysis'),
('Machine Learning', 'Applied machine learning fundamentals'),
('Product Management', 'Product discovery, roadmap, and prioritization'),
('Communication', 'Verbal and written communication'),
('Project Management', 'Project planning and coordination'),
('UI/UX Design', 'User interface and user experience design'),
('Leadership', 'Coaching, delegation, and leadership capability'),
('System Design', 'Architectural and system design capability');

-- ==========================================
-- 2. Employees
-- ==========================================

-- HR and managers are inserted first because they are also employees.
INSERT INTO employee (
    employee_number,
    full_name,
    date_of_birth,
    address,
    national_identity_number,
    phone_number,
    hire_date,
    manager_employee_id
) VALUES
('EMP001', 'Andi Susanto', '1987-02-14', 'Jl. Merdeka No. 10, Bandung', '3201011402870001', '081234567890', '2018-01-15', NULL),
('EMP002', 'Budi Hartono', '1986-09-21', 'Jl. Asia Afrika No. 22, Bandung', '3201012109860002', '081234567891', '2017-08-01', NULL),
('EMP003', 'Dian Purnama', '1985-03-15', 'Jl. Merdeka No. 1, Bandung', '3201011503850003', '082345678900', '2015-06-10', NULL),
('EMP004', 'Eko Prasetyo', '1983-07-22', 'Jl. Sudirman No. 5, Jakarta', '3201012207830004', '082345678901', '2014-04-20', NULL),
('EMP005', 'Fitriani Rahma', '1988-11-08', 'Jl. Gatot Subroto No. 10, Bandung', '3201010811880005', '083456789012', '2016-03-01', NULL);

INSERT INTO employee (
    employee_number,
    full_name,
    date_of_birth,
    address,
    national_identity_number,
    phone_number,
    hire_date,
    manager_employee_id
) VALUES
(
    'EMP006', 'Gilang Ramadhan', '2000-05-10', 'Jl. Cihampelas No. 3, Bandung',
    '3201010510060001', '085123456789', '2023-07-01',
    (SELECT id FROM employee WHERE full_name = 'Dian Purnama')
),
(
    'EMP007', 'Hana Kusuma', '1999-08-17', 'Jl. Dipatiukur No. 7, Bandung',
    '3201011708990002', '085234567890', '2022-01-10',
    (SELECT id FROM employee WHERE full_name = 'Dian Purnama')
),
(
    'EMP008', 'Irfan Maulana', '2001-01-25', 'Jl. Setiabudi No. 12, Bandung',
    '3201012501010003', '085345678901', '2024-02-05',
    (SELECT id FROM employee WHERE full_name = 'Dian Purnama')
),
(
    'EMP009', 'Juwita Sari', '1998-12-03', 'Jl. Asia Afrika No. 9, Bandung',
    '3201010312980004', '085456789012', '2021-09-15',
    (SELECT id FROM employee WHERE full_name = 'Eko Prasetyo')
),
(
    'EMP010', 'Kurnia Adi', '2000-09-14', 'Jl. Braga No. 22, Bandung',
    '3201011409000005', '085567890123', '2023-11-01',
    (SELECT id FROM employee WHERE full_name = 'Eko Prasetyo')
),
(
    'EMP011', 'Laila Fitriani', '1997-04-30', 'Jl. Pasteur No. 5, Bandung',
    '3201013004970006', '085678901234', '2020-06-20',
    (SELECT id FROM employee WHERE full_name = 'Fitriani Rahma')
);

-- ==========================================
-- 3. System roles
-- ==========================================

-- Everyone is an employee in the system.
INSERT INTO employee_system_role (employee_id, system_role_id)
SELECT e.id, sr.id
FROM employee e
JOIN system_role sr ON sr.role_code = 'EMPLOYEE';

-- Managers also receive MANAGER access.
INSERT INTO employee_system_role (employee_id, system_role_id)
SELECT e.id, sr.id
FROM employee e
JOIN system_role sr ON sr.role_code = 'MANAGER'
WHERE e.full_name IN ('Dian Purnama', 'Eko Prasetyo', 'Fitriani Rahma');

-- HR staff also receive HR_ADMIN access.
INSERT INTO employee_system_role (employee_id, system_role_id)
SELECT e.id, sr.id
FROM employee e
JOIN system_role sr ON sr.role_code = 'HR_ADMIN'
WHERE e.full_name IN ('Andi Susanto', 'Budi Hartono');

-- ==========================================
-- 4. Career paths
-- ==========================================

INSERT INTO career_path (title, description, created_by_employee_id) VALUES
(
    'Software Engineer Track',
    'Jalur karier untuk engineer bidang pengembangan perangkat lunak',
    (SELECT id FROM employee WHERE full_name = 'Andi Susanto')
),
(
    'Data Analyst Track',
    'Jalur karier untuk bidang analisis dan pengolahan data',
    (SELECT id FROM employee WHERE full_name = 'Budi Hartono')
),
(
    'Product Manager Track',
    'Jalur karier untuk bidang manajemen produk digital',
    (SELECT id FROM employee WHERE full_name = 'Andi Susanto')
),
(
    'HR Track',
    'Jalur karier untuk pengembangan fungsi HR',
    (SELECT id FROM employee WHERE full_name = 'Budi Hartono')
);

INSERT INTO career_path_step (career_path_id, job_role_id, sequence_order, achievement) VALUES
(
    (SELECT id FROM career_path WHERE title = 'Software Engineer Track'),
    (SELECT id FROM job_role WHERE role_name = 'Junior Software Engineer'),
    1,
    'Mampu mengerjakan task development dengan supervisi'
),
(
    (SELECT id FROM career_path WHERE title = 'Software Engineer Track'),
    (SELECT id FROM job_role WHERE role_name = 'Software Engineer'),
    2,
    'Mampu mengerjakan fitur end-to-end secara mandiri'
),
(
    (SELECT id FROM career_path WHERE title = 'Software Engineer Track'),
    (SELECT id FROM job_role WHERE role_name = 'Senior Software Engineer'),
    3,
    'Mampu mendesain solusi teknis dan membimbing junior'
),
(
    (SELECT id FROM career_path WHERE title = 'Software Engineer Track'),
    (SELECT id FROM job_role WHERE role_name = 'Tech Lead'),
    4,
    'Mampu memimpin arah teknis tim'
),
(
    (SELECT id FROM career_path WHERE title = 'Software Engineer Track'),
    (SELECT id FROM job_role WHERE role_name = 'Engineering Manager'),
    5,
    'Mampu mengelola performa dan pengembangan anggota tim'
),
(
    (SELECT id FROM career_path WHERE title = 'Data Analyst Track'),
    (SELECT id FROM job_role WHERE role_name = 'Junior Data Analyst'),
    1,
    'Mampu membersihkan dan menyiapkan data dasar'
),
(
    (SELECT id FROM career_path WHERE title = 'Data Analyst Track'),
    (SELECT id FROM job_role WHERE role_name = 'Data Analyst'),
    2,
    'Mampu membuat laporan dan insight bisnis'
),
(
    (SELECT id FROM career_path WHERE title = 'Data Analyst Track'),
    (SELECT id FROM job_role WHERE role_name = 'Senior Data Analyst'),
    3,
    'Mampu memimpin analisis lintas fungsi'
),
(
    (SELECT id FROM career_path WHERE title = 'Data Analyst Track'),
    (SELECT id FROM job_role WHERE role_name = 'Data Science Lead'),
    4,
    'Mampu mengarahkan strategi data science'
),
(
    (SELECT id FROM career_path WHERE title = 'Data Analyst Track'),
    (SELECT id FROM job_role WHERE role_name = 'Data Analytics Manager'),
    5,
    'Mampu memimpin tim data dan analytics'
),
(
    (SELECT id FROM career_path WHERE title = 'Product Manager Track'),
    (SELECT id FROM job_role WHERE role_name = 'Associate PM'),
    1,
    'Mendukung discovery dan dokumentasi kebutuhan produk'
),
(
    (SELECT id FROM career_path WHERE title = 'Product Manager Track'),
    (SELECT id FROM job_role WHERE role_name = 'Product Manager'),
    2,
    'Memimpin roadmap dan prioritas satu area produk'
),
(
    (SELECT id FROM career_path WHERE title = 'Product Manager Track'),
    (SELECT id FROM job_role WHERE role_name = 'Senior PM'),
    3,
    'Mengelola inisiatif produk strategis lintas tim'
),
(
    (SELECT id FROM career_path WHERE title = 'Product Manager Track'),
    (SELECT id FROM job_role WHERE role_name = 'Head of Product'),
    4,
    'Memimpin strategi produk organisasi'
),
(
    (SELECT id FROM career_path WHERE title = 'HR Track'),
    (SELECT id FROM job_role WHERE role_name = 'HR Administrator'),
    1,
    'Menangani proses operasional HR dan administrasi karyawan'
),
(
    (SELECT id FROM career_path WHERE title = 'HR Track'),
    (SELECT id FROM job_role WHERE role_name = 'HR Manager'),
    2,
    'Memimpin program people development dan talent management'
);

-- ==========================================
-- 5. Employee current role and role history
-- ==========================================

INSERT INTO employee_job_role_history (employee_id, job_role_id, start_date, end_date, is_current) VALUES
(
    (SELECT id FROM employee WHERE full_name = 'Andi Susanto'),
    (SELECT id FROM job_role WHERE role_name = 'HR Administrator'),
    '2018-01-15',
    NULL,
    TRUE
),
(
    (SELECT id FROM employee WHERE full_name = 'Budi Hartono'),
    (SELECT id FROM job_role WHERE role_name = 'HR Administrator'),
    '2017-08-01',
    NULL,
    TRUE
),
(
    (SELECT id FROM employee WHERE full_name = 'Dian Purnama'),
    (SELECT id FROM job_role WHERE role_name = 'Engineering Manager'),
    '2023-01-01',
    NULL,
    TRUE
),
(
    (SELECT id FROM employee WHERE full_name = 'Eko Prasetyo'),
    (SELECT id FROM job_role WHERE role_name = 'Data Analytics Manager'),
    '2022-10-01',
    NULL,
    TRUE
),
(
    (SELECT id FROM employee WHERE full_name = 'Fitriani Rahma'),
    (SELECT id FROM job_role WHERE role_name = 'Head of Product'),
    '2024-01-01',
    NULL,
    TRUE
),
(
    (SELECT id FROM employee WHERE full_name = 'Gilang Ramadhan'),
    (SELECT id FROM job_role WHERE role_name = 'Junior Software Engineer'),
    '2023-07-01',
    NULL,
    TRUE
),
(
    (SELECT id FROM employee WHERE full_name = 'Hana Kusuma'),
    (SELECT id FROM job_role WHERE role_name = 'Junior Software Engineer'),
    '2022-01-10',
    '2024-06-30',
    FALSE
),
(
    (SELECT id FROM employee WHERE full_name = 'Hana Kusuma'),
    (SELECT id FROM job_role WHERE role_name = 'Software Engineer'),
    '2024-07-01',
    NULL,
    TRUE
),
(
    (SELECT id FROM employee WHERE full_name = 'Irfan Maulana'),
    (SELECT id FROM job_role WHERE role_name = 'Junior Software Engineer'),
    '2024-02-05',
    NULL,
    TRUE
),
(
    (SELECT id FROM employee WHERE full_name = 'Juwita Sari'),
    (SELECT id FROM job_role WHERE role_name = 'Junior Data Analyst'),
    '2021-09-15',
    '2023-12-31',
    FALSE
),
(
    (SELECT id FROM employee WHERE full_name = 'Juwita Sari'),
    (SELECT id FROM job_role WHERE role_name = 'Data Analyst'),
    '2024-01-01',
    NULL,
    TRUE
),
(
    (SELECT id FROM employee WHERE full_name = 'Kurnia Adi'),
    (SELECT id FROM job_role WHERE role_name = 'Junior Data Analyst'),
    '2023-11-01',
    NULL,
    TRUE
),
(
    (SELECT id FROM employee WHERE full_name = 'Laila Fitriani'),
    (SELECT id FROM job_role WHERE role_name = 'Associate PM'),
    '2020-06-20',
    NULL,
    TRUE
);

-- ==========================================
-- 6. Employee career plans
-- ==========================================

INSERT INTO employee_career_plan (employee_id, career_path_id, target_job_role_id, target_date, status) VALUES
(
    (SELECT id FROM employee WHERE full_name = 'Andi Susanto'),
    (SELECT id FROM career_path WHERE title = 'HR Track'),
    (SELECT id FROM job_role WHERE role_name = 'HR Manager'),
    '2026-12-31',
    'ACTIVE'
),
(
    (SELECT id FROM employee WHERE full_name = 'Gilang Ramadhan'),
    (SELECT id FROM career_path WHERE title = 'Software Engineer Track'),
    (SELECT id FROM job_role WHERE role_name = 'Senior Software Engineer'),
    '2027-12-31',
    'ACTIVE'
),
(
    (SELECT id FROM employee WHERE full_name = 'Hana Kusuma'),
    (SELECT id FROM career_path WHERE title = 'Software Engineer Track'),
    (SELECT id FROM job_role WHERE role_name = 'Tech Lead'),
    '2027-06-30',
    'ACTIVE'
),
(
    (SELECT id FROM employee WHERE full_name = 'Irfan Maulana'),
    (SELECT id FROM career_path WHERE title = 'Software Engineer Track'),
    (SELECT id FROM job_role WHERE role_name = 'Software Engineer'),
    '2026-06-30',
    'ACTIVE'
),
(
    (SELECT id FROM employee WHERE full_name = 'Juwita Sari'),
    (SELECT id FROM career_path WHERE title = 'Data Analyst Track'),
    (SELECT id FROM job_role WHERE role_name = 'Data Science Lead'),
    '2027-12-31',
    'ACTIVE'
),
(
    (SELECT id FROM employee WHERE full_name = 'Kurnia Adi'),
    (SELECT id FROM career_path WHERE title = 'Data Analyst Track'),
    (SELECT id FROM job_role WHERE role_name = 'Senior Data Analyst'),
    '2027-06-30',
    'ACTIVE'
),
(
    (SELECT id FROM employee WHERE full_name = 'Laila Fitriani'),
    (SELECT id FROM career_path WHERE title = 'Product Manager Track'),
    (SELECT id FROM job_role WHERE role_name = 'Senior PM'),
    '2026-12-31',
    'ACTIVE'
);

-- ==========================================
-- 7. Role skill requirements
-- ==========================================

INSERT INTO role_skill_requirement (job_role_id, skill_id, required_level, is_mandatory) VALUES
(
    (SELECT id FROM job_role WHERE role_name = 'Software Engineer'),
    (SELECT id FROM skill WHERE skill_name = 'PostgreSQL'),
    3,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Software Engineer'),
    (SELECT id FROM skill WHERE skill_name = 'Python'),
    2,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Software Engineer'),
    (SELECT id FROM skill WHERE skill_name = 'JavaScript'),
    3,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Senior Software Engineer'),
    (SELECT id FROM skill WHERE skill_name = 'PostgreSQL'),
    4,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Senior Software Engineer'),
    (SELECT id FROM skill WHERE skill_name = 'System Design'),
    4,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Senior Software Engineer'),
    (SELECT id FROM skill WHERE skill_name = 'Communication'),
    3,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Tech Lead'),
    (SELECT id FROM skill WHERE skill_name = 'Leadership'),
    4,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Data Analyst'),
    (SELECT id FROM skill WHERE skill_name = 'PostgreSQL'),
    3,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Data Analyst'),
    (SELECT id FROM skill WHERE skill_name = 'Data Analysis'),
    3,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Senior Data Analyst'),
    (SELECT id FROM skill WHERE skill_name = 'Data Analysis'),
    4,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Data Science Lead'),
    (SELECT id FROM skill WHERE skill_name = 'Machine Learning'),
    4,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Data Science Lead'),
    (SELECT id FROM skill WHERE skill_name = 'Communication'),
    3,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Product Manager'),
    (SELECT id FROM skill WHERE skill_name = 'Product Management'),
    3,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Product Manager'),
    (SELECT id FROM skill WHERE skill_name = 'Communication'),
    3,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Senior PM'),
    (SELECT id FROM skill WHERE skill_name = 'Project Management'),
    4,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'Senior PM'),
    (SELECT id FROM skill WHERE skill_name = 'Leadership'),
    3,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'HR Manager'),
    (SELECT id FROM skill WHERE skill_name = 'Communication'),
    4,
    TRUE
),
(
    (SELECT id FROM job_role WHERE role_name = 'HR Manager'),
    (SELECT id FROM skill WHERE skill_name = 'Leadership'),
    3,
    TRUE
);

-- ==========================================
-- 8. Employee skill profiles
-- ==========================================

INSERT INTO employee_skill (employee_id, skill_id, current_level, target_level, last_assessed_at, notes) VALUES
(
    (SELECT id FROM employee WHERE full_name = 'Andi Susanto'),
    (SELECT id FROM skill WHERE skill_name = 'Communication'),
    3,
    4,
    '2025-04-15',
    'Needs stronger facilitation for leadership pipeline programs'
),
(
    (SELECT id FROM employee WHERE full_name = 'Andi Susanto'),
    (SELECT id FROM skill WHERE skill_name = 'Leadership'),
    2,
    3,
    '2025-04-15',
    'Growing into people development leadership'
),
(
    (SELECT id FROM employee WHERE full_name = 'Gilang Ramadhan'),
    (SELECT id FROM skill WHERE skill_name = 'PostgreSQL'),
    3,
    4,
    '2025-01-15',
    'Solid on CRUD and reporting queries'
),
(
    (SELECT id FROM employee WHERE full_name = 'Gilang Ramadhan'),
    (SELECT id FROM skill WHERE skill_name = 'Python'),
    2,
    3,
    '2025-01-15',
    'Comfortable with automation scripts'
),
(
    (SELECT id FROM employee WHERE full_name = 'Gilang Ramadhan'),
    (SELECT id FROM skill WHERE skill_name = 'JavaScript'),
    3,
    4,
    '2025-04-10',
    'Ready for more complex frontend tasks'
),
(
    (SELECT id FROM employee WHERE full_name = 'Gilang Ramadhan'),
    (SELECT id FROM skill WHERE skill_name = 'System Design'),
    1,
    4,
    '2025-04-10',
    'Main growth area for senior progression'
),
(
    (SELECT id FROM employee WHERE full_name = 'Hana Kusuma'),
    (SELECT id FROM skill WHERE skill_name = 'PostgreSQL'),
    4,
    4,
    '2025-03-10',
    'Strong SQL design and optimization capability'
),
(
    (SELECT id FROM employee WHERE full_name = 'Hana Kusuma'),
    (SELECT id FROM skill WHERE skill_name = 'React.js'),
    3,
    4,
    '2025-04-10',
    'Needs deeper state management and architecture practice'
),
(
    (SELECT id FROM employee WHERE full_name = 'Hana Kusuma'),
    (SELECT id FROM skill WHERE skill_name = 'Communication'),
    3,
    4,
    '2025-04-10',
    'Good cross-team communication'
),
(
    (SELECT id FROM employee WHERE full_name = 'Hana Kusuma'),
    (SELECT id FROM skill WHERE skill_name = 'Leadership'),
    2,
    4,
    '2025-04-10',
    'Potential future tech lead candidate'
),
(
    (SELECT id FROM employee WHERE full_name = 'Irfan Maulana'),
    (SELECT id FROM skill WHERE skill_name = 'Python'),
    2,
    2,
    '2025-02-05',
    'Meets expected baseline for current level'
),
(
    (SELECT id FROM employee WHERE full_name = 'Irfan Maulana'),
    (SELECT id FROM skill WHERE skill_name = 'JavaScript'),
    2,
    3,
    '2025-02-05',
    'Needs more real project experience'
),
(
    (SELECT id FROM employee WHERE full_name = 'Juwita Sari'),
    (SELECT id FROM skill WHERE skill_name = 'PostgreSQL'),
    3,
    4,
    '2025-02-12',
    'Strong reporting and analytical queries'
),
(
    (SELECT id FROM employee WHERE full_name = 'Juwita Sari'),
    (SELECT id FROM skill WHERE skill_name = 'Data Analysis'),
    4,
    4,
    '2025-02-12',
    'Strong insight generation capability'
),
(
    (SELECT id FROM employee WHERE full_name = 'Juwita Sari'),
    (SELECT id FROM skill WHERE skill_name = 'Machine Learning'),
    3,
    4,
    '2025-05-01',
    'Ready for more advanced experimentation'
),
(
    (SELECT id FROM employee WHERE full_name = 'Kurnia Adi'),
    (SELECT id FROM skill WHERE skill_name = 'Data Analysis'),
    2,
    4,
    '2025-05-01',
    'Needs more business storytelling practice'
),
(
    (SELECT id FROM employee WHERE full_name = 'Kurnia Adi'),
    (SELECT id FROM skill WHERE skill_name = 'Machine Learning'),
    3,
    4,
    '2025-05-01',
    'Good technical base'
),
(
    (SELECT id FROM employee WHERE full_name = 'Laila Fitriani'),
    (SELECT id FROM skill WHERE skill_name = 'Product Management'),
    3,
    4,
    '2025-03-18',
    'Owns roadmap planning well'
),
(
    (SELECT id FROM employee WHERE full_name = 'Laila Fitriani'),
    (SELECT id FROM skill WHERE skill_name = 'Communication'),
    3,
    4,
    '2025-03-18',
    'Strong stakeholder communication'
),
(
    (SELECT id FROM employee WHERE full_name = 'Laila Fitriani'),
    (SELECT id FROM skill WHERE skill_name = 'Project Management'),
    3,
    4,
    '2025-03-18',
    'Needs larger cross-functional delivery ownership'
);

-- ==========================================
-- 9. Certifications
-- ==========================================

INSERT INTO certification (
    employee_id,
    skill_id,
    certification_name,
    issuer,
    issue_date,
    expiry_date
) VALUES
(
    (SELECT id FROM employee WHERE full_name = 'Gilang Ramadhan'),
    (SELECT id FROM skill WHERE skill_name = 'PostgreSQL'),
    'PostgreSQL Associate Certification',
    'PostgreSQL Global Development Group',
    '2024-03-01',
    '2027-03-01'
),
(
    (SELECT id FROM employee WHERE full_name = 'Gilang Ramadhan'),
    (SELECT id FROM skill WHERE skill_name = 'Python'),
    'Python Institute PCEP',
    'Python Institute',
    '2023-07-15',
    '2026-07-15'
),
(
    (SELECT id FROM employee WHERE full_name = 'Hana Kusuma'),
    (SELECT id FROM skill WHERE skill_name = 'React.js'),
    'Meta Front-End Developer Certificate',
    'Meta (Coursera)',
    '2024-01-20',
    '2027-01-20'
),
(
    (SELECT id FROM employee WHERE full_name = 'Juwita Sari'),
    (SELECT id FROM skill WHERE skill_name = 'Data Analysis'),
    'Google Data Analytics Certificate',
    'Google (Coursera)',
    '2023-11-10',
    '2026-11-10'
),
(
    (SELECT id FROM employee WHERE full_name = 'Kurnia Adi'),
    (SELECT id FROM skill WHERE skill_name = 'Machine Learning'),
    'IBM Machine Learning Professional',
    'IBM (Coursera)',
    '2024-06-05',
    '2027-06-05'
),
(
    (SELECT id FROM employee WHERE full_name = 'Laila Fitriani'),
    (SELECT id FROM skill WHERE skill_name = 'Product Management'),
    'Certified Product Manager (CPM)',
    'AIPMM',
    '2023-09-01',
    '2026-09-01'
);

-- ==========================================
-- 10. Skill assessments
-- ==========================================

INSERT INTO skill_assessment (
    employee_id,
    skill_id,
    assessed_by_employee_id,
    title,
    assessment_date,
    assessed_level,
    score,
    assessment_result,
    notes
) VALUES
(
    (SELECT id FROM employee WHERE full_name = 'Gilang Ramadhan'),
    (SELECT id FROM skill WHERE skill_name = 'PostgreSQL'),
    (SELECT id FROM employee WHERE full_name = 'Dian Purnama'),
    'Assessment PostgreSQL Q1 2025',
    '2025-01-15',
    3,
    82.50,
    'MEETS_EXPECTATION',
    'Good SQL fundamentals and data modeling basics'
),
(
    (SELECT id FROM employee WHERE full_name = 'Gilang Ramadhan'),
    (SELECT id FROM skill WHERE skill_name = 'System Design'),
    (SELECT id FROM employee WHERE full_name = 'Dian Purnama'),
    'Assessment System Design Q2 2025',
    '2025-04-10',
    1,
    60.00,
    'DEVELOPING',
    'Needs more experience in scalable design and trade-off analysis'
),
(
    (SELECT id FROM employee WHERE full_name = 'Hana Kusuma'),
    (SELECT id FROM skill WHERE skill_name = 'React.js'),
    (SELECT id FROM employee WHERE full_name = 'Dian Purnama'),
    'Assessment React.js Q2 2025',
    '2025-04-10',
    3,
    78.00,
    'MEETS_EXPECTATION',
    'Solid implementation skill, next step is architecture patterns'
),
(
    (SELECT id FROM employee WHERE full_name = 'Irfan Maulana'),
    (SELECT id FROM skill WHERE skill_name = 'Python'),
    (SELECT id FROM employee WHERE full_name = 'Dian Purnama'),
    'Assessment Python Q1 2025',
    '2025-02-05',
    2,
    80.00,
    'MEETS_EXPECTATION',
    'Baseline is achieved for current role'
),
(
    (SELECT id FROM employee WHERE full_name = 'Juwita Sari'),
    (SELECT id FROM skill WHERE skill_name = 'Machine Learning'),
    (SELECT id FROM employee WHERE full_name = 'Eko Prasetyo'),
    'Assessment Machine Learning Q2 2025',
    '2025-05-01',
    3,
    76.00,
    'DEVELOPING',
    'Needs production-oriented ML use case exposure'
),
(
    (SELECT id FROM employee WHERE full_name = 'Kurnia Adi'),
    (SELECT id FROM skill WHERE skill_name = 'Data Analysis'),
    (SELECT id FROM employee WHERE full_name = 'Eko Prasetyo'),
    'Assessment Data Analysis Q2 2025',
    '2025-05-01',
    2,
    68.00,
    'DEVELOPING',
    'Needs stronger analytical storytelling and dashboard design'
),
(
    (SELECT id FROM employee WHERE full_name = 'Laila Fitriani'),
    (SELECT id FROM skill WHERE skill_name = 'Product Management'),
    (SELECT id FROM employee WHERE full_name = 'Fitriani Rahma'),
    'Assessment Product Management 2025',
    '2025-03-18',
    3,
    86.00,
    'EXCEEDS_EXPECTATION',
    'Very strong product ownership for current level'
),
(
    (SELECT id FROM employee WHERE full_name = 'Andi Susanto'),
    (SELECT id FROM skill WHERE skill_name = 'Leadership'),
    (SELECT id FROM employee WHERE full_name = 'Budi Hartono'),
    'Assessment Leadership for People Development 2025',
    '2025-04-15',
    2,
    72.00,
    'DEVELOPING',
    'Good operational strength, leadership capability still growing'
);

-- ==========================================
-- 11. Role readiness assessments
-- ==========================================

INSERT INTO role_readiness_assessment (
    employee_id,
    target_job_role_id,
    assessed_by_employee_id,
    assessment_date,
    readiness_status,
    comments
) VALUES
(
    (SELECT id FROM employee WHERE full_name = 'Andi Susanto'),
    (SELECT id FROM job_role WHERE role_name = 'HR Manager'),
    (SELECT id FROM employee WHERE full_name = 'Budi Hartono'),
    '2025-04-20',
    'READY_SOON',
    'Needs more leadership exposure through HR strategic initiatives'
),
(
    (SELECT id FROM employee WHERE full_name = 'Gilang Ramadhan'),
    (SELECT id FROM job_role WHERE role_name = 'Software Engineer'),
    (SELECT id FROM employee WHERE full_name = 'Dian Purnama'),
    '2025-04-20',
    'READY_SOON',
    'Close to next role, needs stronger system design understanding'
),
(
    (SELECT id FROM employee WHERE full_name = 'Hana Kusuma'),
    (SELECT id FROM job_role WHERE role_name = 'Tech Lead'),
    (SELECT id FROM employee WHERE full_name = 'Dian Purnama'),
    '2025-04-20',
    'LONG_TERM',
    'Strong engineer, leadership capability still being developed'
),
(
    (SELECT id FROM employee WHERE full_name = 'Juwita Sari'),
    (SELECT id FROM job_role WHERE role_name = 'Data Science Lead'),
    (SELECT id FROM employee WHERE full_name = 'Eko Prasetyo'),
    '2025-05-05',
    'READY_SOON',
    'Needs more advanced ML implementation and team mentoring exposure'
),
(
    (SELECT id FROM employee WHERE full_name = 'Laila Fitriani'),
    (SELECT id FROM job_role WHERE role_name = 'Senior PM'),
    (SELECT id FROM employee WHERE full_name = 'Fitriani Rahma'),
    '2025-03-25',
    'READY_NOW',
    'Already leading initiatives at near-senior level'
);

-- ==========================================
-- 12. Learning activities / internal workshops
-- ==========================================

INSERT INTO learning_activity (
    title,
    activity_type,
    description,
    scheduled_date,
    created_by_employee_id
) VALUES
(
    'Monthly Internal Workshop: System Design Fundamentals',
    'WORKSHOP',
    'Workshop internal bulanan untuk meningkatkan kemampuan system design',
    '2025-07-15',
    (SELECT id FROM employee WHERE full_name = 'Andi Susanto')
),
(
    'Monthly Internal Workshop: Data Storytelling',
    'WORKSHOP',
    'Workshop untuk meningkatkan analisis data dan komunikasi insight bisnis',
    '2025-07-22',
    (SELECT id FROM employee WHERE full_name = 'Budi Hartono')
),
(
    'Leadership Bootcamp for Future Leads',
    'BOOTCAMP',
    'Program pengembangan leadership untuk calon team lead dan manager',
    '2025-08-05',
    (SELECT id FROM employee WHERE full_name = 'Andi Susanto')
);

INSERT INTO learning_activity_skill (learning_activity_id, skill_id) VALUES
(
    (SELECT id FROM learning_activity WHERE title = 'Monthly Internal Workshop: System Design Fundamentals'),
    (SELECT id FROM skill WHERE skill_name = 'System Design')
),
(
    (SELECT id FROM learning_activity WHERE title = 'Monthly Internal Workshop: Data Storytelling'),
    (SELECT id FROM skill WHERE skill_name = 'Data Analysis')
),
(
    (SELECT id FROM learning_activity WHERE title = 'Monthly Internal Workshop: Data Storytelling'),
    (SELECT id FROM skill WHERE skill_name = 'Communication')
),
(
    (SELECT id FROM learning_activity WHERE title = 'Leadership Bootcamp for Future Leads'),
    (SELECT id FROM skill WHERE skill_name = 'Leadership')
),
(
    (SELECT id FROM learning_activity WHERE title = 'Leadership Bootcamp for Future Leads'),
    (SELECT id FROM skill WHERE skill_name = 'Communication')
);

INSERT INTO employee_learning_activity (
    employee_id,
    learning_activity_id,
    attendance_status,
    completion_status,
    feedback
) VALUES
(
    (SELECT id FROM employee WHERE full_name = 'Gilang Ramadhan'),
    (SELECT id FROM learning_activity WHERE title = 'Monthly Internal Workshop: System Design Fundamentals'),
    'REGISTERED',
    'NOT_STARTED',
    NULL
),
(
    (SELECT id FROM employee WHERE full_name = 'Hana Kusuma'),
    (SELECT id FROM learning_activity WHERE title = 'Leadership Bootcamp for Future Leads'),
    'REGISTERED',
    'NOT_STARTED',
    NULL
),
(
    (SELECT id FROM employee WHERE full_name = 'Juwita Sari'),
    (SELECT id FROM learning_activity WHERE title = 'Monthly Internal Workshop: Data Storytelling'),
    'REGISTERED',
    'NOT_STARTED',
    NULL
),
(
    (SELECT id FROM employee WHERE full_name = 'Kurnia Adi'),
    (SELECT id FROM learning_activity WHERE title = 'Monthly Internal Workshop: Data Storytelling'),
    'REGISTERED',
    'NOT_STARTED',
    NULL
),
(
    (SELECT id FROM employee WHERE full_name = 'Andi Susanto'),
    (SELECT id FROM learning_activity WHERE title = 'Leadership Bootcamp for Future Leads'),
    'REGISTERED',
    'NOT_STARTED',
    'Included to support HR leadership progression'
);

-- ==========================================
-- 13. Succession planning
-- ==========================================

INSERT INTO succession_plan (
    critical_job_role_id,
    candidate_employee_id,
    readiness_level,
    notes,
    reviewed_by_employee_id,
    reviewed_at
) VALUES
(
    (SELECT id FROM job_role WHERE role_name = 'Engineering Manager'),
    (SELECT id FROM employee WHERE full_name = 'Hana Kusuma'),
    'LONG_TERM',
    'Potential future engineering manager after technical lead maturity',
    (SELECT id FROM employee WHERE full_name = 'Andi Susanto'),
    '2025-04-25'
),
(
    (SELECT id FROM job_role WHERE role_name = 'Data Analytics Manager'),
    (SELECT id FROM employee WHERE full_name = 'Juwita Sari'),
    'READY_SOON',
    'Strong candidate after more leadership and ML delivery exposure',
    (SELECT id FROM employee WHERE full_name = 'Budi Hartono'),
    '2025-05-10'
),
(
    (SELECT id FROM job_role WHERE role_name = 'Head of Product'),
    (SELECT id FROM employee WHERE full_name = 'Laila Fitriani'),
    'LONG_TERM',
    'High-potential product leader candidate',
    (SELECT id FROM employee WHERE full_name = 'Andi Susanto'),
    '2025-03-30'
),
(
    (SELECT id FROM job_role WHERE role_name = 'HR Manager'),
    (SELECT id FROM employee WHERE full_name = 'Andi Susanto'),
    'READY_SOON',
    'Operationally strong, needs more people leadership experience',
    (SELECT id FROM employee WHERE full_name = 'Budi Hartono'),
    '2025-04-20'
);

-- ==========================================
-- Example queries for the new schema
-- ==========================================

-- 1. Show all employees with current role, active career path, next role, and target role.
SELECT
    e.full_name,
    vcr.current_job_role,
    cp.title AS career_path,
    vnr.next_job_role,
    jr_target.role_name AS target_role,
    ecp.target_date
FROM employee e
LEFT JOIN v_employee_current_role vcr
    ON vcr.employee_id = e.id
LEFT JOIN employee_career_plan ecp
    ON ecp.employee_id = e.id
   AND ecp.status = 'ACTIVE'
LEFT JOIN career_path cp
    ON cp.id = ecp.career_path_id
LEFT JOIN v_employee_next_role vnr
    ON vnr.employee_id = e.id
LEFT JOIN job_role jr_target
    ON jr_target.id = ecp.target_job_role_id
ORDER BY e.full_name;

-- 2. Show skills owned by each employee with current and target level.
SELECT
    e.full_name,
    s.skill_name,
    es.current_level,
    es.target_level,
    es.last_assessed_at
FROM employee e
JOIN employee_skill es
    ON e.id = es.employee_id
JOIN skill s
    ON s.id = es.skill_id
ORDER BY e.full_name, s.skill_name;

-- 3. Show employee certifications.
SELECT
    e.full_name,
    c.certification_name,
    c.issuer,
    c.issue_date,
    c.expiry_date
FROM employee e
JOIN certification c
    ON e.id = c.employee_id
ORDER BY e.full_name, c.certification_name;

-- 4. Show skill assessment results.
SELECT
    e.full_name,
    s.skill_name,
    sa.assessment_date,
    sa.assessed_level,
    sa.score,
    sa.assessment_result,
    assessor.full_name AS assessed_by
FROM skill_assessment sa
JOIN employee e
    ON sa.employee_id = e.id
JOIN skill s
    ON sa.skill_id = s.id
JOIN employee assessor
    ON sa.assessed_by_employee_id = assessor.id
ORDER BY sa.assessment_date, e.full_name;

-- 5. Gap analysis: compare employee current skill with target role requirement.
SELECT
    e.full_name,
    jr_target.role_name AS target_role,
    s.skill_name,
    COALESCE(es.current_level, 0) AS current_level,
    rsr.required_level,
    (rsr.required_level - COALESCE(es.current_level, 0)) AS gap_level
FROM employee_career_plan ecp
JOIN employee e
    ON e.id = ecp.employee_id
JOIN job_role jr_target
    ON jr_target.id = ecp.target_job_role_id
JOIN role_skill_requirement rsr
    ON rsr.job_role_id = ecp.target_job_role_id
JOIN skill s
    ON s.id = rsr.skill_id
LEFT JOIN employee_skill es
    ON es.employee_id = e.id
   AND es.skill_id = rsr.skill_id
WHERE ecp.status = 'ACTIVE'
  AND COALESCE(es.current_level, 0) < rsr.required_level
ORDER BY e.full_name, gap_level DESC, s.skill_name;

-- 6. Employees who already have certification.
SELECT full_name
FROM employee
WHERE id IN (
    SELECT employee_id
    FROM certification
)
ORDER BY full_name;

-- 7. Number of employees per active career path.
SELECT
    cp.title,
    COUNT(ecp.employee_id) AS total_employee
FROM career_path cp
LEFT JOIN employee_career_plan ecp
    ON cp.id = ecp.career_path_id
   AND ecp.status = 'ACTIVE'
GROUP BY cp.id, cp.title
ORDER BY cp.title;

-- 8. Show employees who are ready or almost ready for promotion.
SELECT
    e.full_name,
    jr.role_name AS target_role,
    rra.readiness_status,
    rra.assessment_date,
    rra.comments
FROM role_readiness_assessment rra
JOIN employee e
    ON e.id = rra.employee_id
JOIN job_role jr
    ON jr.id = rra.target_job_role_id
WHERE rra.readiness_status IN ('READY_NOW', 'READY_SOON')
ORDER BY rra.assessment_date DESC, e.full_name;

-- 9. Show workshop participants and the skills covered by each workshop.
SELECT
    la.title AS learning_activity,
    e.full_name,
    ela.attendance_status,
    ela.completion_status,
    s.skill_name
FROM employee_learning_activity ela
JOIN learning_activity la
    ON la.id = ela.learning_activity_id
JOIN employee e
    ON e.id = ela.employee_id
LEFT JOIN learning_activity_skill las
    ON las.learning_activity_id = la.id
LEFT JOIN skill s
    ON s.id = las.skill_id
ORDER BY la.title, e.full_name, s.skill_name;
