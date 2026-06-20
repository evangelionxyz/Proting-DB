# Chen-Based ERD - Career Plan and Succession Planning System

This file provides a **Chen-based conceptual ERD** for the database.

> Note: Mermaid does not support native Chen notation directly.
> Because of that, this diagram uses a `flowchart` to approximate Chen style:
> - rectangles = entities
> - diamonds = relationships
> - labels on arrows = relationship meaning

## Chen-Based Conceptual ERD

```mermaid
flowchart TD
    Employee[Employee]
    SystemRole[System Role]
    JobRole[Job Role]
    CareerPath[Career Path]
    Skill[Skill]
    Certification[Certification]
    SkillAssessment[Skill Assessment]
    RoleReadinessAssessment[Role Readiness Assessment]
    LearningActivity[Learning Activity]
    SuccessionPlan[Succession Plan]

    R1{assigned access role}
    R2{reports to}
    R3{holds current or past role}
    R4{has career plan}
    R5{contains steps}
    R6{targets role}
    R7{requires skill}
    R8{has skill profile}
    R9{earns}
    R10{is assessed on}
    R11{is assessed for readiness to}
    R12{participates in}
    R13{covers skill}
    R14{identifies candidate for}
    R15{created by}

    Employee --> R1 --> SystemRole
    Employee --> R2 --> Employee
    Employee --> R3 --> JobRole
    Employee --> R4 --> CareerPath
    CareerPath --> R5 --> JobRole
    Employee --> R6 --> JobRole
    JobRole --> R7 --> Skill
    Employee --> R8 --> Skill
    Employee --> R9 --> Certification
    Certification --> Skill
    Employee --> R10 --> SkillAssessment
    SkillAssessment --> Skill
    Employee --> R11 --> RoleReadinessAssessment
    RoleReadinessAssessment --> JobRole
    Employee --> R12 --> LearningActivity
    LearningActivity --> R13 --> Skill
    SuccessionPlan --> R14 --> JobRole
    SuccessionPlan --> Employee
    CareerPath --> R15 --> Employee
```

## Conceptual Meaning

This Chen-based diagram focuses on the main business concepts instead of implementation tables.

### Main entities
- `Employee`
- `System Role`
- `Job Role`
- `Career Path`
- `Skill`
- `Certification`
- `Skill Assessment`
- `Role Readiness Assessment`
- `Learning Activity`
- `Succession Plan`

### Main relationships
- an employee **is assigned** system roles
- an employee **reports to** another employee
- an employee **holds** a job role
- an employee **has** a career plan
- a career path **contains** ordered job roles
- a career plan **targets** a future job role
- a job role **requires** skills
- an employee **has** skills
- an employee **earns** certifications
- an employee **is assessed on** skills
- an employee **is assessed for readiness** for a role
- an employee **participates in** learning activities
- a learning activity **covers** skills
- a succession plan **identifies** an employee as candidate for a critical role

## Conceptual vs Physical ERD

### `ERD_CHEN.md`
Use this when you want to explain:
- business meaning
- high-level relationships
- system scope
- conceptual design for class or presentation

### `ERD.md`
Use this when you want to explain:
- actual tables
- foreign keys
- implementation detail
- database structure
