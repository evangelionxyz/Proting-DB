# ERD - Career Plan and Succession Planning System

This ERD shows the main relationships in the database.

```mermaid
erDiagram
    EMPLOYEE {
        int id PK
        varchar employee_number UK
        varchar full_name
        date date_of_birth
        text address
        varchar national_identity_number UK
        varchar phone_number
        date hire_date
        int manager_employee_id FK
    }

    SYSTEM_ROLE {
        int id PK
        varchar role_code UK
        varchar role_name
    }

    EMPLOYEE_SYSTEM_ROLE {
        int employee_id PK, FK
        int system_role_id PK, FK
        timestamp assigned_at
    }

    JOB_ROLE {
        int id PK
        varchar role_name UK
        varchar role_category
        text description
    }

    SKILL {
        int id PK
        varchar skill_name UK
        text description
    }

    CAREER_PATH {
        int id PK
        varchar title UK
        text description
        int created_by_employee_id FK
        timestamp created_at
    }

    CAREER_PATH_STEP {
        int id PK
        int career_path_id FK
        int job_role_id FK
        int sequence_order
        text achievement
    }

    EMPLOYEE_JOB_ROLE_HISTORY {
        int id PK
        int employee_id FK
        int job_role_id FK
        date start_date
        date end_date
        boolean is_current
    }

    EMPLOYEE_CAREER_PLAN {
        int id PK
        int employee_id FK
        int career_path_id FK
        int target_job_role_id FK
        date target_date
        varchar status
        timestamp created_at
    }

    ROLE_SKILL_REQUIREMENT {
        int id PK
        int job_role_id FK
        int skill_id FK
        int required_level
        boolean is_mandatory
    }

    EMPLOYEE_SKILL {
        int id PK
        int employee_id FK
        int skill_id FK
        int current_level
        int target_level
        date last_assessed_at
        text notes
    }

    CERTIFICATION {
        int id PK
        int employee_id FK
        int skill_id FK
        varchar certification_name
        varchar issuer
        date issue_date
        date expiry_date
    }

    SKILL_ASSESSMENT {
        int id PK
        int employee_id FK
        int skill_id FK
        int assessed_by_employee_id FK
        varchar title
        date assessment_date
        int assessed_level
        numeric score
        varchar assessment_result
        text notes
    }

    ROLE_READINESS_ASSESSMENT {
        int id PK
        int employee_id FK
        int target_job_role_id FK
        int assessed_by_employee_id FK
        date assessment_date
        varchar readiness_status
        text comments
    }

    LEARNING_ACTIVITY {
        int id PK
        varchar title
        varchar activity_type
        text description
        date scheduled_date
        int created_by_employee_id FK
    }

    LEARNING_ACTIVITY_SKILL {
        int learning_activity_id PK, FK
        int skill_id PK, FK
    }

    EMPLOYEE_LEARNING_ACTIVITY {
        int id PK
        int employee_id FK
        int learning_activity_id FK
        varchar attendance_status
        varchar completion_status
        text feedback
    }

    SUCCESSION_PLAN {
        int id PK
        int critical_job_role_id FK
        int candidate_employee_id FK
        varchar readiness_level
        text notes
        int reviewed_by_employee_id FK
        date reviewed_at
    }

    EMPLOYEE ||--o{ EMPLOYEE : manages
    EMPLOYEE ||--o{ EMPLOYEE_SYSTEM_ROLE : has
    SYSTEM_ROLE ||--o{ EMPLOYEE_SYSTEM_ROLE : grants

    EMPLOYEE ||--o{ CAREER_PATH : creates
    CAREER_PATH ||--o{ CAREER_PATH_STEP : contains
    JOB_ROLE ||--o{ CAREER_PATH_STEP : defines

    EMPLOYEE ||--o{ EMPLOYEE_JOB_ROLE_HISTORY : holds
    JOB_ROLE ||--o{ EMPLOYEE_JOB_ROLE_HISTORY : assigned_in

    EMPLOYEE ||--o{ EMPLOYEE_CAREER_PLAN : owns
    CAREER_PATH ||--o{ EMPLOYEE_CAREER_PLAN : selected_for
    JOB_ROLE ||--o{ EMPLOYEE_CAREER_PLAN : targets

    JOB_ROLE ||--o{ ROLE_SKILL_REQUIREMENT : requires
    SKILL ||--o{ ROLE_SKILL_REQUIREMENT : needed

    EMPLOYEE ||--o{ EMPLOYEE_SKILL : has
    SKILL ||--o{ EMPLOYEE_SKILL : measured_as

    EMPLOYEE ||--o{ CERTIFICATION : earns
    SKILL ||--o{ CERTIFICATION : relates_to

    EMPLOYEE ||--o{ SKILL_ASSESSMENT : receives
    EMPLOYEE ||--o{ SKILL_ASSESSMENT : performs
    SKILL ||--o{ SKILL_ASSESSMENT : evaluates

    EMPLOYEE ||--o{ ROLE_READINESS_ASSESSMENT : receives
    EMPLOYEE ||--o{ ROLE_READINESS_ASSESSMENT : performs
    JOB_ROLE ||--o{ ROLE_READINESS_ASSESSMENT : targets

    EMPLOYEE ||--o{ LEARNING_ACTIVITY : creates
    LEARNING_ACTIVITY ||--o{ LEARNING_ACTIVITY_SKILL : covers
    SKILL ||--o{ LEARNING_ACTIVITY_SKILL : included_in

    EMPLOYEE ||--o{ EMPLOYEE_LEARNING_ACTIVITY : attends
    LEARNING_ACTIVITY ||--o{ EMPLOYEE_LEARNING_ACTIVITY : has

    JOB_ROLE ||--o{ SUCCESSION_PLAN : critical_role
    EMPLOYEE ||--o{ SUCCESSION_PLAN : candidate
    EMPLOYEE ||--o{ SUCCESSION_PLAN : reviews
```

## Reading the ERD

### People and access
- `employee` is the main person table.
- `employee.manager_employee_id` creates the reporting hierarchy.
- `employee_system_role` links employees to system permissions such as HR admin or manager access.

### Career progression
- `job_role` stores business roles.
- `career_path` and `career_path_step` define role progression order.
- `employee_job_role_history` stores actual assigned roles over time.
- `employee_career_plan` stores the employee's active development target.

### Skill development
- `role_skill_requirement` defines required skills for a role.
- `employee_skill` stores the employee's current skill level.
- `skill_assessment` stores assessment events.

### Learning and succession
- `learning_activity` supports internal workshops and training programs.
- `employee_learning_activity` tracks participation.
- `succession_plan` tracks replacement candidates for critical roles.
