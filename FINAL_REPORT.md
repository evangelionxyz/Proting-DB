# LAPORAN TUGAS BESAR
## Perancangan Basis Data Sistem Career Plan dan Succession Planning

---

## 1. Pendahuluan

### 1.1 Latar Belakang
Perusahaan membutuhkan sistem yang dapat membantu karyawan berkembang secara terarah sesuai jalur karier yang tersedia. Dalam proses tersebut, perusahaan tidak hanya perlu menyimpan data karyawan, tetapi juga perlu mengelola informasi mengenai jabatan saat ini, target pengembangan karier, kebutuhan kompetensi untuk setiap jabatan, hasil asesmen keterampilan, pelatihan internal, serta kesiapan karyawan untuk menempati posisi yang lebih tinggi di masa depan.

Pada banyak organisasi, proses pengembangan karier sering dilakukan secara manual atau tersebar di berbagai file dan aplikasi. Hal ini menyebabkan data sulit dipantau, sulit dianalisis, dan berpotensi menimbulkan inkonsistensi. Selain itu, kebutuhan perusahaan tidak hanya sebatas promosi jabatan, tetapi juga mencakup **succession planning**, yaitu penyiapan kandidat pengganti untuk posisi-posisi penting.

Berdasarkan kebutuhan tersebut, dirancang sebuah basis data **Career Plan dan Succession Planning System**. Sistem ini mendukung proses pengelolaan jalur karier, penilaian kompetensi, pengembangan keterampilan, kegiatan pembelajaran seperti workshop internal bulanan, hingga identifikasi kandidat suksesi untuk jabatan kritis.

### 1.2 Rumusan Masalah
Adapun rumusan masalah dalam perancangan basis data ini adalah sebagai berikut:

1. Bagaimana merancang basis data yang dapat menyimpan data karyawan beserta struktur pelaporan/manajernya?
2. Bagaimana memodelkan jalur karier dan tahapan jabatan secara terstruktur?
3. Bagaimana menyimpan data keterampilan, kebutuhan kompetensi untuk setiap jabatan, dan hasil asesmen keterampilan karyawan?
4. Bagaimana mendukung kegiatan pengembangan seperti workshop, pelatihan, atau bootcamp internal?
5. Bagaimana memodelkan succession planning agar perusahaan dapat mengetahui kandidat pengganti untuk jabatan kritis?
6. Bagaimana mendesain data agar manager dan HR tetap diperlakukan sebagai employee, sehingga semua orang memiliki kesempatan pengembangan yang sama?

### 1.3 Tujuan
Tujuan dari perancangan basis data ini adalah:

1. Membuat model basis data yang terstruktur untuk mendukung pengelolaan career plan dan succession planning.
2. Menyediakan penyimpanan data karyawan, jabatan, career path, skill, asesmen, sertifikasi, pelatihan, dan suksesi.
3. Menghilangkan redundansi data, khususnya pada pemisahan tabel manager dan HR administrator.
4. Memungkinkan analisis gap kompetensi antara kemampuan karyawan dengan kebutuhan jabatan target.
5. Mendukung pengambilan keputusan terkait promosi, pengembangan karyawan, dan suksesi jabatan.

### 1.4 Ruang Lingkup
Ruang lingkup basis data ini meliputi:

- data master employee
- data system role untuk hak akses aplikasi
- data job role/jabatan bisnis
- data career path dan urutan tahapan jabatan
- riwayat jabatan karyawan
- rencana karier karyawan
- data skill dan kebutuhan skill per jabatan
- data skill karyawan
- data sertifikasi
- data asesmen skill
- data asesmen kesiapan jabatan
- data learning activity/workshop
- data succession plan

---

## 2. ERD

ERD sistem ini telah dibuat dalam format Mermaid. Secara konsep, rancangan ini menggunakan prinsip bahwa **manager dan HR tetap merupakan employee**, sehingga tidak dibuat tabel orang yang terpisah.

### 2.1 Penjelasan Umum ERD
Entitas utama pada sistem ini adalah:

- `employee`
- `system_role`
- `job_role`
- `career_path`
- `career_path_step`
- `employee_job_role_history`
- `employee_career_plan`
- `skill`
- `role_skill_requirement`
- `employee_skill`
- `certification`
- `skill_assessment`
- `role_readiness_assessment`
- `learning_activity`
- `learning_activity_skill`
- `employee_learning_activity`
- `succession_plan`

Relasi utama yang terbentuk antara lain:

- employee dapat memiliki manager yang juga employee
- employee dapat memiliki lebih dari satu system role
- career path terdiri dari beberapa tahapan jabatan
- employee memiliki riwayat jabatan dan rencana karier
- job role membutuhkan skill tertentu
- employee memiliki skill dan dapat dinilai melalui asesmen
- employee dapat mengikuti learning activity
- succession plan menghubungkan jabatan kritis dengan kandidat employee

### 2.2 ERD Mermaid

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

---

## 3. Model Relasional

Model relasional dari basis data yang dirancang adalah sebagai berikut.

### 3.1 Daftar Relasi

1. **EMPLOYEE**(
   `id` PK,
   `employee_number` UK,
   `full_name`,
   `date_of_birth`,
   `address`,
   `national_identity_number` UK,
   `phone_number`,
   `hire_date`,
   `manager_employee_id` FK -> EMPLOYEE.id
)

2. **SYSTEM_ROLE**(
   `id` PK,
   `role_code` UK,
   `role_name`
)

3. **EMPLOYEE_SYSTEM_ROLE**(
   `employee_id` PK FK -> EMPLOYEE.id,
   `system_role_id` PK FK -> SYSTEM_ROLE.id,
   `assigned_at`
)

4. **JOB_ROLE**(
   `id` PK,
   `role_name` UK,
   `role_category`,
   `description`
)

5. **SKILL**(
   `id` PK,
   `skill_name` UK,
   `description`
)

6. **CAREER_PATH**(
   `id` PK,
   `title` UK,
   `description`,
   `created_by_employee_id` FK -> EMPLOYEE.id,
   `created_at`
)

7. **CAREER_PATH_STEP**(
   `id` PK,
   `career_path_id` FK -> CAREER_PATH.id,
   `job_role_id` FK -> JOB_ROLE.id,
   `sequence_order`,
   `achievement`
)

8. **EMPLOYEE_JOB_ROLE_HISTORY**(
   `id` PK,
   `employee_id` FK -> EMPLOYEE.id,
   `job_role_id` FK -> JOB_ROLE.id,
   `start_date`,
   `end_date`,
   `is_current`
)

9. **EMPLOYEE_CAREER_PLAN**(
   `id` PK,
   `employee_id` FK -> EMPLOYEE.id,
   `career_path_id` FK -> CAREER_PATH.id,
   `target_job_role_id` FK -> JOB_ROLE.id,
   `target_date`,
   `status`,
   `created_at`
)

10. **ROLE_SKILL_REQUIREMENT**(
    `id` PK,
    `job_role_id` FK -> JOB_ROLE.id,
    `skill_id` FK -> SKILL.id,
    `required_level`,
    `is_mandatory`
)

11. **EMPLOYEE_SKILL**(
    `id` PK,
    `employee_id` FK -> EMPLOYEE.id,
    `skill_id` FK -> SKILL.id,
    `current_level`,
    `target_level`,
    `last_assessed_at`,
    `notes`
)

12. **CERTIFICATION**(
    `id` PK,
    `employee_id` FK -> EMPLOYEE.id,
    `skill_id` FK -> SKILL.id,
    `certification_name`,
    `issuer`,
    `issue_date`,
    `expiry_date`
)

13. **SKILL_ASSESSMENT**(
    `id` PK,
    `employee_id` FK -> EMPLOYEE.id,
    `skill_id` FK -> SKILL.id,
    `assessed_by_employee_id` FK -> EMPLOYEE.id,
    `title`,
    `assessment_date`,
    `assessed_level`,
    `score`,
    `assessment_result`,
    `notes`
)

14. **ROLE_READINESS_ASSESSMENT**(
    `id` PK,
    `employee_id` FK -> EMPLOYEE.id,
    `target_job_role_id` FK -> JOB_ROLE.id,
    `assessed_by_employee_id` FK -> EMPLOYEE.id,
    `assessment_date`,
    `readiness_status`,
    `comments`
)

15. **LEARNING_ACTIVITY**(
    `id` PK,
    `title`,
    `activity_type`,
    `description`,
    `scheduled_date`,
    `created_by_employee_id` FK -> EMPLOYEE.id
)

16. **LEARNING_ACTIVITY_SKILL**(
    `learning_activity_id` PK FK -> LEARNING_ACTIVITY.id,
    `skill_id` PK FK -> SKILL.id
)

17. **EMPLOYEE_LEARNING_ACTIVITY**(
    `id` PK,
    `employee_id` FK -> EMPLOYEE.id,
    `learning_activity_id` FK -> LEARNING_ACTIVITY.id,
    `attendance_status`,
    `completion_status`,
    `feedback`
)

18. **SUCCESSION_PLAN**(
    `id` PK,
    `critical_job_role_id` FK -> JOB_ROLE.id,
    `candidate_employee_id` FK -> EMPLOYEE.id,
    `readiness_level`,
    `notes`,
    `reviewed_by_employee_id` FK -> EMPLOYEE.id,
    `reviewed_at`
)

### 3.2 View Pendukung
Selain tabel utama, sistem ini juga memiliki view untuk mempermudah pembacaan data.

1. **V_EMPLOYEE_CURRENT_ROLE**
   - menampilkan jabatan saat ini dari setiap employee

2. **V_EMPLOYEE_NEXT_ROLE**
   - menampilkan next role yang diturunkan dari current role dan urutan career path

### 3.3 Penjelasan Model Relasional
Model relasional di atas menunjukkan bahwa desain dibuat dalam bentuk yang terstruktur dan minim redundansi. Sebagai contoh:

- data employee hanya disimpan satu kali pada tabel `employee`
- peran sebagai HR atau manager tidak disimpan sebagai entitas orang terpisah, tetapi sebagai hak akses pada `employee_system_role`
- current role disimpan pada `employee_job_role_history`
- next role tidak disimpan langsung, tetapi dihitung dari `career_path_step`
- target role disimpan pada `employee_career_plan`

Pendekatan ini membuat data lebih konsisten, mudah dianalisis, dan lebih mudah dikembangkan di masa depan.

---

## 4. Struktur Tabel

Pada bagian ini ditampilkan struktur tabel utama beserta penjelasannya.

### 4.1 Tabel `employee`

```sql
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
```

**Penjelasan:**
- Menyimpan seluruh data karyawan.
- Digunakan sebagai tabel utama untuk semua orang di sistem, termasuk employee biasa, manager, dan HR.
- Atribut `manager_employee_id` digunakan untuk membentuk hierarki pelaporan.

---

### 4.2 Tabel `system_role`

```sql
CREATE TABLE system_role (
    id SERIAL PRIMARY KEY,
    role_code VARCHAR(50) NOT NULL UNIQUE,
    role_name VARCHAR(100) NOT NULL
);
```

**Penjelasan:**
- Menyimpan daftar role akses sistem.
- Contoh data: `EMPLOYEE`, `MANAGER`, `HR_ADMIN`.
- Berfungsi untuk memisahkan role aplikasi dari jabatan bisnis.

---

### 4.3 Tabel `employee_system_role`

```sql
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
```

**Penjelasan:**
- Menyimpan relasi many-to-many antara employee dan system role.
- Satu employee bisa memiliki lebih dari satu role sistem.
- Contoh: seorang manager tetap memiliki role `EMPLOYEE` dan `MANAGER`.

---

### 4.4 Tabel `job_role`

```sql
CREATE TABLE job_role (
    id SERIAL PRIMARY KEY,
    role_name VARCHAR(100) NOT NULL UNIQUE,
    role_category VARCHAR(50),
    description TEXT
);
```

**Penjelasan:**
- Menyimpan daftar jabatan bisnis.
- Contoh: `Junior Software Engineer`, `Software Engineer`, `Senior PM`, `HR Manager`.
- Tabel ini menjadi acuan utama untuk jalur karier, riwayat jabatan, dan suksesi.

---

### 4.5 Tabel `skill`

```sql
CREATE TABLE skill (
    id SERIAL PRIMARY KEY,
    skill_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);
```

**Penjelasan:**
- Menyimpan daftar skill/kompetensi.
- Tidak menyimpan level global, karena level skill tergantung pada employee atau job role.

---

### 4.6 Tabel `career_path`

```sql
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
```

**Penjelasan:**
- Menyimpan jalur karier.
- Contoh: `Software Engineer Track`, `Data Analyst Track`, `HR Track`.
- Dibuat oleh employee tertentu, biasanya HR atau pihak yang berwenang.

---

### 4.7 Tabel `career_path_step`

```sql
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
```

**Penjelasan:**
- Menyimpan tahapan jabatan di dalam suatu career path.
- Atribut `sequence_order` menunjukkan urutan progression.
- Digunakan untuk menentukan next role secara otomatis.

---

### 4.8 Tabel `employee_job_role_history`

```sql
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
```

```sql
CREATE UNIQUE INDEX uq_employee_current_job_role
    ON employee_job_role_history(employee_id)
    WHERE is_current = TRUE;
```

**Penjelasan:**
- Menyimpan riwayat jabatan employee.
- Mendukung pencatatan promosi atau perpindahan jabatan.
- Unique index memastikan hanya ada satu jabatan aktif/current untuk setiap employee.

---

### 4.9 Tabel `employee_career_plan`

```sql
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
```

```sql
CREATE UNIQUE INDEX uq_employee_active_career_plan
    ON employee_career_plan(employee_id)
    WHERE status = 'ACTIVE';
```

**Penjelasan:**
- Menyimpan rencana pengembangan karier employee.
- Satu employee hanya boleh memiliki satu career plan aktif.
- Berisi target jabatan dan target waktu pencapaian.

---

### 4.10 Tabel `role_skill_requirement`

```sql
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
```

**Penjelasan:**
- Menyimpan kebutuhan skill untuk setiap job role.
- Digunakan untuk mengukur kesiapan employee terhadap jabatan target.
- `required_level` dibatasi antara 0 sampai 5.

---

### 4.11 Tabel `employee_skill`

```sql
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
```

**Penjelasan:**
- Menyimpan profil skill setiap employee.
- Berisi level kemampuan saat ini dan target level yang ingin dicapai.
- Satu employee hanya boleh memiliki satu record untuk satu skill.

---

### 4.12 Tabel `certification`

```sql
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
```

**Penjelasan:**
- Menyimpan sertifikasi yang dimiliki employee.
- Dapat dikaitkan ke skill tertentu.
- Digunakan sebagai bukti kompetensi formal.

---

### 4.13 Tabel `skill_assessment`

```sql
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
```

**Penjelasan:**
- Menyimpan hasil penilaian skill employee.
- Penilai juga berupa employee, sehingga tidak perlu tabel manager terpisah.
- Hasil asesmen dapat berupa level, skor, hasil evaluasi, dan catatan.

---

### 4.14 Tabel `role_readiness_assessment`

```sql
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
```

**Penjelasan:**
- Menyimpan penilaian kesiapan employee terhadap jabatan target.
- Sangat penting untuk kebutuhan promosi dan succession planning.
- Status kesiapan dibatasi pada nilai tertentu agar konsisten.

---

### 4.15 Tabel `learning_activity`

```sql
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
```

**Penjelasan:**
- Menyimpan kegiatan pembelajaran dan pengembangan.
- Contohnya workshop internal bulanan, training, mentoring, atau bootcamp.
- Tabel ini mendukung kebutuhan pengembangan selain promosi jabatan.

---

### 4.16 Tabel `learning_activity_skill`

```sql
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
```

**Penjelasan:**
- Menghubungkan learning activity dengan skill yang dikembangkan.
- Satu kegiatan dapat melatih lebih dari satu skill.
- Satu skill juga dapat muncul di banyak kegiatan.

---

### 4.17 Tabel `employee_learning_activity`

```sql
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
```

**Penjelasan:**
- Menyimpan partisipasi employee pada learning activity.
- Dapat melacak status kehadiran, progress penyelesaian, dan feedback.

---

### 4.18 Tabel `succession_plan`

```sql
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
```

**Penjelasan:**
- Menyimpan kandidat pengganti untuk jabatan kritis.
- Membantu organisasi menyiapkan suksesi jabatan strategis.
- Tabel ini berbeda dari career plan karena berfokus pada kebutuhan organisasi, bukan target individu semata.

---

### 4.19 View `v_employee_current_role`

```sql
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
```

**Penjelasan:**
- View ini menampilkan jabatan aktif/current dari setiap employee.
- Mempermudah query tanpa harus join berulang ke riwayat jabatan.

---

### 4.20 View `v_employee_next_role`

```sql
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
```

**Penjelasan:**
- View ini digunakan untuk menentukan next role secara otomatis.
- Dengan adanya view ini, atribut `next_role` tidak perlu disimpan langsung pada tabel employee.

---

## 5. Script SQL

Script SQL pada proyek ini dipisahkan menjadi dua file utama.

### 5.1 File Script

1. **`ddl.sql`**
   - berisi seluruh perintah `CREATE TABLE`, `CREATE INDEX`, dan `CREATE VIEW`
   - digunakan untuk membangun struktur basis data

2. **`dml.sql`**
   - berisi data contoh (`INSERT INTO`) untuk pengujian
   - berisi contoh query analisis yang relevan dengan kebutuhan sistem

### 5.2 Isi Script SQL

#### a. `ddl.sql`
File ini berisi:
- pembuatan tabel master
- pembuatan tabel transaksi/relasional
- foreign key dan constraint
- unique index
- view pendukung

#### b. `dml.sql`
File ini berisi:
- data sample employee
- data role sistem
- data job role
- data skill
- data career path
- data riwayat jabatan
- data career plan
- data requirement skill per jabatan
- data skill employee
- data sertifikasi
- data asesmen
- data learning activity
- data succession plan
- query contoh untuk menampilkan dan menganalisis data

### 5.3 Cara Menjalankan Script
Urutan eksekusi script adalah:

1. Jalankan file `ddl.sql`
2. Jalankan file `dml.sql`

Contoh umum eksekusi di PostgreSQL:

```sql
-- Jalankan struktur database terlebih dahulu
\i ddl.sql

-- Setelah itu isi data contoh
\i dml.sql
```

### 5.4 Contoh Query yang Tersedia pada `dml.sql`
Beberapa contoh query yang telah disediakan antara lain:

- menampilkan employee beserta current role, career path, next role, dan target role
- menampilkan skill yang dimiliki employee
- menampilkan sertifikasi employee
- menampilkan hasil skill assessment
- melakukan gap analysis antara skill employee dan requirement target role
- menampilkan employee yang siap atau hampir siap promosi
- menampilkan peserta workshop dan skill yang dicakup

### 5.5 Mekanisme Pengumpulan Script SQL
Sesuai instruksi tugas, script SQL dapat dikumpulkan dalam bentuk:

- file `.zip` yang berisi `ddl.sql` dan `dml.sql`, atau
- link terpisah menuju file script SQL

Dalam proyek ini, file yang disiapkan adalah:

- `ddl.sql`
- `dml.sql`
- `README.md`
- `ERD.md`
- `ERD_CHEN.md`
- `FINAL_REPORT.md`

---

## Kesimpulan

Berdasarkan hasil perancangan, basis data **Career Plan dan Succession Planning System** berhasil dirancang untuk mendukung proses pengelolaan pengembangan karyawan secara terstruktur. Desain ini mampu mengakomodasi data employee, jalur karier, kebutuhan skill, asesmen, workshop, hingga succession planning.

Kelebihan utama dari desain ini adalah:

1. menggunakan satu tabel `employee` untuk semua orang, termasuk manager dan HR
2. memisahkan job role dari system role
3. menurunkan next role dari career path, bukan menyimpannya secara redundan
4. mendukung analisis gap skill terhadap target jabatan
5. mendukung learning activity dan succession planning dalam satu sistem terpadu

Dengan demikian, basis data ini dapat menjadi fondasi yang baik untuk pengembangan aplikasi career planning dan talent management di lingkungan perusahaan.
