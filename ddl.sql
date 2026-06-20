-- Career Plan and Succession Planning System
-- PostgreSQL DDL
--
-- Design principles:
-- 1. Manager and HR are also employees, so there is only one employee table.
-- 2. Job role progression is normalized through job_role + career_path_step.
-- 3. Next role is derived from the active career plan and current role, not stored in employee.
-- 4. Skills are assessed per employee and required per role.
-- 5. Learning activities (for example monthly internal workshops) are tracked explicitly.
-- 6. Succession planning is separated from personal career planning.

-- ==========================================
-- 1. Master data
-- ==========================================

CREATE TABLE employee (
    id SERIAL PRIMARY KEY,
    employee_number VARCHAR(30) UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    address TEXT,
    national_identity_number VARCHAR(20) UNIQUE,
    phone_number VARCHAR(20),
    hire_date DATE,
    manager_employee_id INT,

    CONSTRAINT fk_employee_manager
        FOREIGN KEY (manager_employee_id)
        REFERENCES employee(id)
);

CREATE TABLE system_role (
    id SERIAL PRIMARY KEY,
    role_code VARCHAR(50) NOT NULL UNIQUE,
    role_name VARCHAR(100) NOT NULL
);

CREATE TABLE employee_system_role (
    employee_id INT NOT NULL,
    system_role_id INT NOT NULL,
    assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (employee_id, system_role_id),

    CONSTRAINT fk_employee_system_role_employee
        FOREIGN KEY (employee_id)
        REFERENCES employee(id),

    CONSTRAINT fk_employee_system_role_role
        FOREIGN KEY (system_role_id)
        REFERENCES system_role(id)
);

CREATE TABLE job_role (
    id SERIAL PRIMARY KEY,
    role_name VARCHAR(100) NOT NULL UNIQUE,
    role_category VARCHAR(50),
    description TEXT
);

CREATE TABLE skill (
    id SERIAL PRIMARY KEY,
    skill_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

-- ==========================================
-- 2. Career path and role progression
-- ==========================================

CREATE TABLE career_path (
    id SERIAL PRIMARY KEY,
    title VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_by_employee_id INT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_career_path_creator
        FOREIGN KEY (created_by_employee_id)
        REFERENCES employee(id)
);

CREATE TABLE career_path_step (
    id SERIAL PRIMARY KEY,
    career_path_id INT NOT NULL,
    job_role_id INT NOT NULL,
    sequence_order INT NOT NULL,
    achievement TEXT,

    CONSTRAINT fk_career_path_step_path
        FOREIGN KEY (career_path_id)
        REFERENCES career_path(id),

    CONSTRAINT fk_career_path_step_role
        FOREIGN KEY (job_role_id)
        REFERENCES job_role(id),

    CONSTRAINT uq_career_path_step_sequence
        UNIQUE (career_path_id, sequence_order),

    CONSTRAINT uq_career_path_step_role
        UNIQUE (career_path_id, job_role_id),

    CONSTRAINT chk_career_path_step_sequence
        CHECK (sequence_order > 0)
);

CREATE TABLE employee_job_role_history (
    id SERIAL PRIMARY KEY,
    employee_id INT NOT NULL,
    job_role_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    is_current BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT fk_employee_job_role_history_employee
        FOREIGN KEY (employee_id)
        REFERENCES employee(id),

    CONSTRAINT fk_employee_job_role_history_role
        FOREIGN KEY (job_role_id)
        REFERENCES job_role(id),

    CONSTRAINT chk_employee_job_role_history_dates
        CHECK (end_date IS NULL OR end_date >= start_date)
);

-- At most one current role per employee.
CREATE UNIQUE INDEX uq_employee_current_job_role
    ON employee_job_role_history(employee_id)
    WHERE is_current = TRUE;

CREATE TABLE employee_career_plan (
    id SERIAL PRIMARY KEY,
    employee_id INT NOT NULL,
    career_path_id INT NOT NULL,
    target_job_role_id INT,
    target_date DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_employee_career_plan_employee
        FOREIGN KEY (employee_id)
        REFERENCES employee(id),

    CONSTRAINT fk_employee_career_plan_path
        FOREIGN KEY (career_path_id)
        REFERENCES career_path(id),

    CONSTRAINT fk_employee_career_plan_target_role
        FOREIGN KEY (target_job_role_id)
        REFERENCES job_role(id),

    CONSTRAINT chk_employee_career_plan_status
        CHECK (status IN ('ACTIVE', 'COMPLETED', 'CANCELLED'))
);

-- At most one active career plan per employee.
CREATE UNIQUE INDEX uq_employee_active_career_plan
    ON employee_career_plan(employee_id)
    WHERE status = 'ACTIVE';

-- ==========================================
-- 3. Role skill requirements and employee skill profile
-- ==========================================

CREATE TABLE role_skill_requirement (
    id SERIAL PRIMARY KEY,
    job_role_id INT NOT NULL,
    skill_id INT NOT NULL,
    required_level INT NOT NULL,
    is_mandatory BOOLEAN NOT NULL DEFAULT TRUE,

    CONSTRAINT fk_role_skill_requirement_role
        FOREIGN KEY (job_role_id)
        REFERENCES job_role(id),

    CONSTRAINT fk_role_skill_requirement_skill
        FOREIGN KEY (skill_id)
        REFERENCES skill(id),

    CONSTRAINT uq_role_skill_requirement
        UNIQUE (job_role_id, skill_id),

    CONSTRAINT chk_role_skill_requirement_level
        CHECK (required_level BETWEEN 0 AND 5)
);

CREATE TABLE employee_skill (
    id SERIAL PRIMARY KEY,
    employee_id INT NOT NULL,
    skill_id INT NOT NULL,
    current_level INT NOT NULL DEFAULT 0,
    target_level INT,
    last_assessed_at DATE,
    notes TEXT,

    CONSTRAINT fk_employee_skill_employee
        FOREIGN KEY (employee_id)
        REFERENCES employee(id),

    CONSTRAINT fk_employee_skill_skill
        FOREIGN KEY (skill_id)
        REFERENCES skill(id),

    CONSTRAINT uq_employee_skill
        UNIQUE (employee_id, skill_id),

    CONSTRAINT chk_employee_skill_current_level
        CHECK (current_level BETWEEN 0 AND 5),

    CONSTRAINT chk_employee_skill_target_level
        CHECK (target_level IS NULL OR target_level BETWEEN 0 AND 5)
);

CREATE TABLE certification (
    id SERIAL PRIMARY KEY,
    employee_id INT NOT NULL,
    skill_id INT,
    certification_name VARCHAR(150) NOT NULL,
    issuer VARCHAR(100),
    issue_date DATE,
    expiry_date DATE,

    CONSTRAINT fk_certification_employee
        FOREIGN KEY (employee_id)
        REFERENCES employee(id),

    CONSTRAINT fk_certification_skill
        FOREIGN KEY (skill_id)
        REFERENCES skill(id),

    CONSTRAINT chk_certification_dates
        CHECK (expiry_date IS NULL OR issue_date IS NULL OR expiry_date >= issue_date)
);

-- ==========================================
-- 4. Assessments
-- ==========================================

CREATE TABLE skill_assessment (
    id SERIAL PRIMARY KEY,
    employee_id INT NOT NULL,
    skill_id INT NOT NULL,
    assessed_by_employee_id INT NOT NULL,
    title VARCHAR(150),
    assessment_date DATE NOT NULL,
    assessed_level INT,
    score NUMERIC(5,2),
    assessment_result VARCHAR(50),
    notes TEXT,

    CONSTRAINT fk_skill_assessment_employee
        FOREIGN KEY (employee_id)
        REFERENCES employee(id),

    CONSTRAINT fk_skill_assessment_skill
        FOREIGN KEY (skill_id)
        REFERENCES skill(id),

    CONSTRAINT fk_skill_assessment_assessor
        FOREIGN KEY (assessed_by_employee_id)
        REFERENCES employee(id),

    CONSTRAINT chk_skill_assessment_level
        CHECK (assessed_level IS NULL OR assessed_level BETWEEN 0 AND 5),

    CONSTRAINT chk_skill_assessment_result
        CHECK (
            assessment_result IS NULL
            OR assessment_result IN ('BEGINNER', 'DEVELOPING', 'MEETS_EXPECTATION', 'EXCEEDS_EXPECTATION')
        )
);

CREATE TABLE role_readiness_assessment (
    id SERIAL PRIMARY KEY,
    employee_id INT NOT NULL,
    target_job_role_id INT NOT NULL,
    assessed_by_employee_id INT NOT NULL,
    assessment_date DATE NOT NULL,
    readiness_status VARCHAR(30) NOT NULL,
    comments TEXT,

    CONSTRAINT fk_role_readiness_assessment_employee
        FOREIGN KEY (employee_id)
        REFERENCES employee(id),

    CONSTRAINT fk_role_readiness_assessment_target_role
        FOREIGN KEY (target_job_role_id)
        REFERENCES job_role(id),

    CONSTRAINT fk_role_readiness_assessment_assessor
        FOREIGN KEY (assessed_by_employee_id)
        REFERENCES employee(id),

    CONSTRAINT chk_role_readiness_assessment_status
        CHECK (readiness_status IN ('READY_NOW', 'READY_SOON', 'LONG_TERM', 'NOT_READY'))
);

-- ==========================================
-- 5. Learning activities / workshops
-- ==========================================

CREATE TABLE learning_activity (
    id SERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    activity_type VARCHAR(50) NOT NULL,
    description TEXT,
    scheduled_date DATE,
    created_by_employee_id INT,

    CONSTRAINT fk_learning_activity_creator
        FOREIGN KEY (created_by_employee_id)
        REFERENCES employee(id),

    CONSTRAINT chk_learning_activity_type
        CHECK (activity_type IN ('WORKSHOP', 'TRAINING', 'COURSE', 'MENTORING', 'BOOTCAMP'))
);

CREATE TABLE learning_activity_skill (
    learning_activity_id INT NOT NULL,
    skill_id INT NOT NULL,

    PRIMARY KEY (learning_activity_id, skill_id),

    CONSTRAINT fk_learning_activity_skill_activity
        FOREIGN KEY (learning_activity_id)
        REFERENCES learning_activity(id),

    CONSTRAINT fk_learning_activity_skill_skill
        FOREIGN KEY (skill_id)
        REFERENCES skill(id)
);

CREATE TABLE employee_learning_activity (
    id SERIAL PRIMARY KEY,
    employee_id INT NOT NULL,
    learning_activity_id INT NOT NULL,
    attendance_status VARCHAR(30) NOT NULL DEFAULT 'REGISTERED',
    completion_status VARCHAR(30),
    feedback TEXT,

    CONSTRAINT fk_employee_learning_activity_employee
        FOREIGN KEY (employee_id)
        REFERENCES employee(id),

    CONSTRAINT fk_employee_learning_activity_activity
        FOREIGN KEY (learning_activity_id)
        REFERENCES learning_activity(id),

    CONSTRAINT uq_employee_learning_activity
        UNIQUE (employee_id, learning_activity_id),

    CONSTRAINT chk_employee_learning_activity_attendance
        CHECK (attendance_status IN ('REGISTERED', 'ATTENDED', 'ABSENT', 'CANCELLED')),

    CONSTRAINT chk_employee_learning_activity_completion
        CHECK (
            completion_status IS NULL
            OR completion_status IN ('NOT_STARTED', 'IN_PROGRESS', 'COMPLETED')
        )
);

-- ==========================================
-- 6. Succession planning
-- ==========================================

CREATE TABLE succession_plan (
    id SERIAL PRIMARY KEY,
    critical_job_role_id INT NOT NULL,
    candidate_employee_id INT NOT NULL,
    readiness_level VARCHAR(30) NOT NULL,
    notes TEXT,
    reviewed_by_employee_id INT,
    reviewed_at DATE,

    CONSTRAINT fk_succession_plan_role
        FOREIGN KEY (critical_job_role_id)
        REFERENCES job_role(id),

    CONSTRAINT fk_succession_plan_candidate
        FOREIGN KEY (candidate_employee_id)
        REFERENCES employee(id),

    CONSTRAINT fk_succession_plan_reviewer
        FOREIGN KEY (reviewed_by_employee_id)
        REFERENCES employee(id),

    CONSTRAINT uq_succession_plan_role_candidate
        UNIQUE (critical_job_role_id, candidate_employee_id),

    CONSTRAINT chk_succession_plan_readiness
        CHECK (readiness_level IN ('READY_NOW', 'READY_SOON', 'LONG_TERM'))
);

-- ==========================================
-- 7. Helpful views
-- ==========================================

-- Current role per employee.
CREATE VIEW v_employee_current_role AS
SELECT
    e.id AS employee_id,
    e.full_name,
    ejrh.job_role_id,
    jr.role_name AS current_job_role,
    ejrh.start_date
FROM employee e
LEFT JOIN employee_job_role_history ejrh
    ON ejrh.employee_id = e.id
   AND ejrh.is_current = TRUE
LEFT JOIN job_role jr
    ON jr.id = ejrh.job_role_id;

-- Next role is derived from the active career plan + current role position in the path.
CREATE VIEW v_employee_next_role AS
SELECT
    ecp.employee_id,
    e.full_name,
    cp.id AS career_path_id,
    cp.title AS career_path_title,
    jr_current.role_name AS current_job_role,
    jr_next.id AS next_job_role_id,
    jr_next.role_name AS next_job_role
FROM employee_career_plan ecp
JOIN employee e
    ON e.id = ecp.employee_id
JOIN employee_job_role_history ejrh
    ON ejrh.employee_id = ecp.employee_id
   AND ejrh.is_current = TRUE
JOIN career_path cp
    ON cp.id = ecp.career_path_id
JOIN career_path_step cps_current
    ON cps_current.career_path_id = cp.id
   AND cps_current.job_role_id = ejrh.job_role_id
LEFT JOIN career_path_step cps_next
    ON cps_next.career_path_id = cps_current.career_path_id
   AND cps_next.sequence_order = cps_current.sequence_order + 1
LEFT JOIN job_role jr_current
    ON jr_current.id = cps_current.job_role_id
LEFT JOIN job_role jr_next
    ON jr_next.id = cps_next.job_role_id
WHERE ecp.status = 'ACTIVE';
