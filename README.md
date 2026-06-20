# Career Plan and Succession Planning System Database

This project contains a PostgreSQL database design for a **career planning**, **skill assessment**, **learning development**, and **succession planning** system.

## Files

- `ddl.sql` — database schema / table definitions
- `dml.sql` — sample seed data and example queries
- `ERD.md` — physical/logical entity relationship diagram in Mermaid format
- `ERD_CHEN.md` — Chen-based conceptual ERD in Mermaid flowchart format

## Business Goal

This database is designed to help a company:

- assess employee skills
- plan employee career growth
- recommend learning activities such as monthly internal workshops
- evaluate readiness for the next role
- support succession planning for important positions

Example progression:

- `Junior Software Engineer -> Software Engineer -> Senior Software Engineer -> Tech Lead`

The design also supports the idea that:

- **managers are also employees**
- **HR staff are also employees**
- everyone can have a career plan, skill development path, and learning opportunities

---

## Main Design Decisions

### 1. One employee table for everyone

The schema uses a single `employee` table.

This means:

- regular employees are stored in `employee`
- managers are also stored in `employee`
- HR administrators are also stored in `employee`

Instead of separate `manager` and `hr_administrator` tables, the system uses:

- `manager_employee_id` in `employee` for reporting structure
- `system_role` and `employee_system_role` for application access roles

This avoids duplicated person data and makes the model more flexible.

### 2. Job role is different from system role

The schema separates:

- **job role**: business position such as `Software Engineer`, `Senior PM`, `HR Manager`
- **system role**: access or permission role such as `EMPLOYEE`, `MANAGER`, `HR_ADMIN`

This distinction is important because someone can be:

- a job role of `Engineering Manager`
- and a system role of `MANAGER`

Or:

- a job role of `HR Administrator`
- and a system role of `HR_ADMIN`

### 3. `next_role` is derived, not stored

The old design stored:

- `current_job_role`
- `next_role`
- `target_role`

inside `employee`.

In the new design:

- current role is stored in `employee_job_role_history`
- target role is stored in `employee_career_plan`
- next role is **derived** from the active career path sequence

This removes duplication and prevents inconsistent data.

### 4. Skills are measured per employee and required per role

A skill does not have one global level.

Instead:

- `employee_skill` stores an employee's current and target level
- `role_skill_requirement` stores the required level for a job role
- `skill_assessment` stores formal assessment results

This allows the system to calculate skill gaps for promotion readiness.

### 5. Career planning is different from succession planning

The schema separates:

- **career planning**: the employee's own growth path
- **succession planning**: the company's backup plan for critical roles

This is why `employee_career_plan` and `succession_plan` are different tables.

---

## Core Functional Areas

## 1. Employee and access management

### `employee`
Stores all people in the system.

Important fields:

- `employee_number`
- `full_name`
- `manager_employee_id`
- personal details such as address and phone number

### `system_role`
Stores application-level roles:

- `EMPLOYEE`
- `MANAGER`
- `HR_ADMIN`

### `employee_system_role`
Many-to-many mapping between employees and system roles.

---

## 2. Role progression and career path

### `job_role`
Stores business roles such as:

- `Junior Software Engineer`
- `Software Engineer`
- `Senior Software Engineer`
- `HR Manager`

### `career_path`
Represents a development track, for example:

- Software Engineer Track
- Data Analyst Track
- Product Manager Track
- HR Track

### `career_path_step`
Defines the ordered steps inside a career path using `sequence_order`.

Example:

- step 1 = `Junior Software Engineer`
- step 2 = `Software Engineer`
- step 3 = `Senior Software Engineer`

### `employee_job_role_history`
Stores actual role assignment history.

This supports:

- current role tracking
- promotion history
- role movement over time

### `employee_career_plan`
Stores the employee's active development plan.

It contains:

- selected career path
- target job role
- target date
- plan status

---

## 3. Skill management

### `skill`
Master table for all skills.

Examples:

- PostgreSQL
- Python
- Communication
- Leadership
- System Design

### `role_skill_requirement`
Defines what skill levels are needed for a role.

Example:

- `Senior Software Engineer` may require:
  - PostgreSQL level 4
  - System Design level 4
  - Communication level 3

### `employee_skill`
Stores an employee's current skill profile.

It includes:

- `current_level`
- `target_level`
- `last_assessed_at`
- notes

---

## 4. Assessment

### `skill_assessment`
Stores assessments for individual skills.

Examples:

- PostgreSQL assessment
- React.js assessment
- Leadership assessment

### `role_readiness_assessment`
Stores readiness evaluation for a target role.

Examples:

- `READY_NOW`
- `READY_SOON`
- `LONG_TERM`
- `NOT_READY`

This is useful when deciding whether an employee is ready for promotion.

---

## 5. Learning and workshop development

### `learning_activity`
Stores development activities such as:

- internal workshops
- training
- courses
- mentoring
- bootcamps

### `learning_activity_skill`
Connects a learning activity with the skills it develops.

### `employee_learning_activity`
Tracks employee participation, attendance, completion, and feedback.

This part of the model supports your requirement for **monthly internal workshops**.

---

## 6. Succession planning

### `succession_plan`
Stores succession candidates for critical roles.

Examples:

- who can become the next Engineering Manager
- who is a future candidate for Head of Product

Possible readiness levels:

- `READY_NOW`
- `READY_SOON`
- `LONG_TERM`

---

## Important Views

### `v_employee_current_role`
Shows the employee's current assigned role.

### `v_employee_next_role`
Derives the employee's next role from:

- active career plan
- current role
- career path sequence

This is the replacement for the old `next_role` column.

---

## Example Workflow

### Promotion and development workflow

1. HR creates a career path
2. HR defines the ordered roles in that path
3. HR or managers define required skills per role
4. Employee is assigned a current job role
5. Employee receives an active career plan
6. Manager assesses employee skills
7. System identifies skill gaps against the target role
8. Employee joins workshops or training to close the gap
9. Manager or HR performs a readiness assessment
10. Employee is promoted when ready

---

## Why this design is better than the old one

### Old design issues

- separate `manager` and `hr_administrator` tables duplicated person data
- `current_job_role`, `next_role`, and `target_role` were stored directly in `employee`
- `skill.level` was global even though skill level should depend on employee or role
- assessments referenced the `manager` table only

### New design improvements

- one employee table for all people
- manager relationship handled by self-reference
- system access handled by role mapping
- next role derived from career path steps
- role skill requirements are explicit
- workshops and learning activities are modeled properly
- succession planning is clearly separated from career planning

---

## Example Questions This Database Can Answer

- What is each employee's current role?
- What is the next role for each employee in their active career plan?
- What skills are required for the employee's target role?
- What skill gaps still need to be closed?
- Which employees are `READY_NOW` or `READY_SOON` for promotion?
- Which workshops should be assigned to an employee based on their gap?
- Who are the succession candidates for a critical role?

---

## Suggested Usage Order

1. Run `ddl.sql`
2. Run `dml.sql`
3. Execute the example queries in `dml.sql`
4. Open `ERD.md` to view the physical/logical relationship diagram
5. Open `ERD_CHEN.md` to view the Chen-based conceptual diagram

---

## ERD Preview

See full diagram in `ERD.md`.

For a more conceptual Chen-style view, see `ERD_CHEN.md`.

```mermaid
erDiagram
    EMPLOYEE ||--o{ EMPLOYEE : manages
    EMPLOYEE ||--o{ EMPLOYEE_SYSTEM_ROLE : has
    SYSTEM_ROLE ||--o{ EMPLOYEE_SYSTEM_ROLE : grants
    EMPLOYEE ||--o{ EMPLOYEE_JOB_ROLE_HISTORY : holds
    JOB_ROLE ||--o{ EMPLOYEE_JOB_ROLE_HISTORY : assigned
    CAREER_PATH ||--o{ CAREER_PATH_STEP : contains
    JOB_ROLE ||--o{ CAREER_PATH_STEP : defines
    EMPLOYEE ||--o{ EMPLOYEE_CAREER_PLAN : owns
    CAREER_PATH ||--o{ EMPLOYEE_CAREER_PLAN : selected
    JOB_ROLE ||--o{ EMPLOYEE_CAREER_PLAN : targets
    JOB_ROLE ||--o{ ROLE_SKILL_REQUIREMENT : requires
    SKILL ||--o{ ROLE_SKILL_REQUIREMENT : needed
    EMPLOYEE ||--o{ EMPLOYEE_SKILL : has
    SKILL ||--o{ EMPLOYEE_SKILL : measures
    EMPLOYEE ||--o{ SKILL_ASSESSMENT : receives
    EMPLOYEE ||--o{ SKILL_ASSESSMENT : performs
    SKILL ||--o{ SKILL_ASSESSMENT : evaluates
    EMPLOYEE ||--o{ ROLE_READINESS_ASSESSMENT : receives
    EMPLOYEE ||--o{ ROLE_READINESS_ASSESSMENT : performs
    JOB_ROLE ||--o{ ROLE_READINESS_ASSESSMENT : targets
    LEARNING_ACTIVITY ||--o{ LEARNING_ACTIVITY_SKILL : covers
    SKILL ||--o{ LEARNING_ACTIVITY_SKILL : included_in
    EMPLOYEE ||--o{ EMPLOYEE_LEARNING_ACTIVITY : attends
    LEARNING_ACTIVITY ||--o{ EMPLOYEE_LEARNING_ACTIVITY : has
    JOB_ROLE ||--o{ SUCCESSION_PLAN : critical_role
    EMPLOYEE ||--o{ SUCCESSION_PLAN : candidate
```
