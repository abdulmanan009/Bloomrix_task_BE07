# Task BE07 — School Management System (Database Fundamentals & MySQL)

A normalized (3NF) MySQL relational database design for a **School Management System**, including DDL schema, sample seed data, verification queries, an Entity-Relationship (ER) diagram, and detailed relationship & normalization documentation.

---

## Project Structure

| File | Purpose |
|---|---|
| [schema.sql](schema.sql) | Creates `school_management_db` and all 6 tables with primary keys, foreign keys, unique constraints, `CHECK` constraints, `NULL`/`DEFAULT` rules, and indexes. |
| [seed.sql](seed.sql) | Inserts realistic sample records into all 6 tables in parent-to-child order. |
| [queries.sql](queries.sql) | Sample `SELECT ... JOIN` reporting queries demonstrating `1:N` and `M:N` relationships. |
| [er_diagram.png](er_diagram.png) | Visual Entity-Relationship Diagram (Crow's Foot notation). |
| [er_diagram.svg](er_diagram.svg) | Scalable vector version of the ER Diagram. |
| [task_be07.txt](task_be07.txt) | Original assignment brief and requirements. |

---

## Entity-Relationship (ER) Diagram

![School Management System ER Diagram](er_diagram.png)

### Interactive Mermaid ER Diagram

```mermaid
erDiagram
    teachers ||--o{ classes : "teaches (1:N)"
    courses ||--o{ classes : "offers (1:N)"
    students ||--o{ enrollments : "registers (1:N)"
    classes ||--o{ enrollments : "contains (1:N)"
    students ||--o{ student_attendance : "attends (1:N)"
    classes ||--o{ student_attendance : "tracks (1:N)"

    teachers {
        INT id PK
        VARCHAR employee_code UK
        VARCHAR first_name
        VARCHAR last_name
        VARCHAR email UK
        VARCHAR phone
        VARCHAR specialization
        TEXT bio
        DATE hire_date
        DECIMAL salary
        TINYINT is_active
        DATETIME created_at
        DATETIME updated_at
    }

    courses {
        INT id PK
        VARCHAR course_code UK
        VARCHAR title
        TEXT description
        INT credit_hours
        DECIMAL tuition_fee
        TINYINT is_active
        DATETIME created_at
    }

    classes {
        INT id PK
        INT course_id FK
        INT teacher_id FK
        VARCHAR section_name
        VARCHAR academic_term
        VARCHAR room_number
        VARCHAR schedule_time
        INT max_capacity
        TINYINT is_active
        DATETIME created_at
    }

    students {
        INT id PK
        VARCHAR roll_number UK
        VARCHAR first_name
        VARCHAR last_name
        VARCHAR email UK
        VARCHAR phone
        DATE date_of_birth
        ENUM gender
        TEXT address
        TINYINT is_active
        DATETIME created_at
        DATETIME updated_at
    }

    enrollments {
        INT id PK
        INT student_id FK
        INT class_id FK
        DATETIME enrolled_at
        ENUM status
        DECIMAL final_grade
    }

    student_attendance {
        INT id PK
        INT student_id FK
        INT class_id FK
        DATE attendance_date
        ENUM status
        TEXT remarks
        DATETIME recorded_at
    }
```

---

## Database Schema & Data Types Overview

All required MySQL data types from the assignment topics are applied appropriately across the 6 tables:

| Data Type | Where Used & Why |
|---|---|
| `INT UNSIGNED` | Surrogate primary keys (`id`) and foreign keys (`course_id`, `teacher_id`, `student_id`, `class_id`), plus `credit_hours` and `max_capacity`. |
| `VARCHAR` | Variable-length strings with bounded lengths: `employee_code`, `roll_number`, `course_code`, `first_name`, `last_name`, `email`, `phone`, `section_name`, `academic_term`, `room_number`, `schedule_time`. |
| `TEXT` | Unbounded optional prose fields: `teachers.bio`, `students.address`, `courses.description`, `student_attendance.remarks`. |
| `DATE` | Calendar dates without time: `teachers.hire_date`, `students.date_of_birth`, `student_attendance.attendance_date`. |
| `DATETIME` | Exact timestamps: `enrolled_at`, `recorded_at`, `created_at`, `updated_at`. |
| `DECIMAL` | Exact fixed-point numeric values (avoids floating-point rounding errors): `teachers.salary` `DECIMAL(10,2)`, `courses.tuition_fee` `DECIMAL(8,2)`, `enrollments.final_grade` `DECIMAL(5,2)`. |
| `TINYINT(1)` (BOOLEAN) | Active status flags (`is_active` with `DEFAULT 1`). |
| `ENUM` | Controlled domain values: `students.gender`, `enrollments.status`, `student_attendance.status`. |

---

## Constraints, Indexes & Referential Integrity

### 1. Primary Keys
Every table uses a surrogate integer primary key (`id INT UNSIGNED NOT NULL AUTO_INCREMENT`) for fast joins, immutable identifiers, and compact foreign-key references.

### 2. Unique Constraints
* `teachers`: `UNIQUE (employee_code)`, `UNIQUE (email)` — prevents duplicate staff IDs or emails.
* `students`: `UNIQUE (roll_number)`, `UNIQUE (email)` — guarantees each student has a unique roll number and email.
* `courses`: `UNIQUE (course_code)` — prevents duplicate subject codes (e.g., `CS-101`).
* `classes`: `UNIQUE (course_id, academic_term, section_name)` — prevents creating two identical sections of the same course in the same term.
* `enrollments`: `UNIQUE (student_id, class_id)` — ensures a student cannot enroll in the same class section twice.
* `student_attendance`: `UNIQUE (student_id, class_id, attendance_date)` — ensures only one attendance record exists per student, per class, per calendar date.

### 3. NULL & DEFAULT Constraints
* Core identifying and relational columns are strictly `NOT NULL`.
* Optional fields (`phone`, `bio`, `address`, `description`, `room_number`, `final_grade`, `remarks`) allow `NULL`.
* Sensible defaults prevent missing-state bugs: `is_active DEFAULT 1`, `credit_hours DEFAULT 3`, `max_capacity DEFAULT 30`, `tuition_fee DEFAULT 0.00`, `salary DEFAULT 0.00`, `enrollments.status DEFAULT 'active'`, `student_attendance.status DEFAULT 'present'`, `created_at DEFAULT CURRENT_TIMESTAMP`.

### 4. Referential Integrity (`ON UPDATE` / `ON DELETE`)
* `classes.course_id → courses.id` and `classes.teacher_id → teachers.id` use `ON UPDATE CASCADE ON DELETE RESTRICT` so an instructor or course with active scheduled classes cannot be accidentally deleted without reassigning or archiving classes first.
* `enrollments` and `student_attendance` use `ON UPDATE CASCADE ON DELETE CASCADE` on `student_id` and `class_id` so orphaned enrollment or attendance rows never remain if a test student or canceled class is removed.

### 5. Indexes
Dedicated secondary indexes are defined on:
* All foreign-key columns (`course_id`, `teacher_id`, `student_id`, `class_id`) for fast `JOIN` execution.
* Frequently filtered/sorted columns: `(last_name, first_name)`, `courses.title`, `classes.academic_term`, `enrollments.status`, `student_attendance.attendance_date`, `student_attendance.status`, and `is_active`.

---

## Relationship Design & Justification

### 1. `courses` → `classes` (**One-to-Many / 1:N**)
* **Why selected:** A single academic course (e.g., `CS-101: Database Fundamentals & MySQL`) can be offered across multiple sections (`Section A`, `Section B`) and multiple terms (`Fall 2026`, `Spring 2027`). Each class section belongs to exactly one course. Separating `courses` from `classes` prevents repeating course title, description, credit hours, and tuition fee on every scheduled section.

### 2. `teachers` → `classes` (**One-to-Many / 1:N**)
* **Why selected:** One teacher can instruct multiple class sections across the week or across terms, while each class section is assigned one primary teacher (`teacher_id`). Storing `teacher_id` as a foreign key on `classes` keeps teacher profile data in `teachers` (updating a teacher's phone or email only changes one row).

### 3. `students` ↔ `classes` via `enrollments` (**Many-to-Many / M:N**)
* **Why selected:** A student can enroll in many classes, and each class contains many students. Relational databases cannot directly model an `M:N` relationship between two tables without an associative/junction table.
* **Why `enrollments` is modeled as two `1:N` links (`students → enrollments` and `classes → enrollments`):**
  * It cleanly resolves the `M:N` relationship into two normalized `1:N` relationships.
  * It holds relationship-specific attributes (`enrolled_at`, `status`, `final_grade`) that do not belong on `students` or `classes` alone.
  * `UNIQUE (student_id, class_id)` prevents duplicate enrollments.

### 4. `students` → `student_attendance` and `classes` → `student_attendance` (**One-to-Many / 1:N each**)
* **Why selected:** Over a semester, one student accumulates many attendance records, and one class accumulates many attendance records across dates and students. Linking `student_attendance` to both `students` and `classes` with a composite `UNIQUE (student_id, class_id, attendance_date)` constraint enables fast daily roll calls and per-student/per-class attendance reports without duplicating student names, course titles, or schedules.

---

## Database Normalization (1NF, 2NF, 3NF)

1. **First Normal Form (1NF):**
   * Every column holds atomic values (e.g., `first_name` and `last_name` are separate; no comma-separated lists of courses or attendance dates).
   * Every table has a unique primary key (`id`).
2. **Second Normal Form (2NF):**
   * Already satisfies 1NF, and every non-key attribute depends on the full primary key (`id`), as well as the full candidate key on composite-unique tables (`enrollments` and `student_attendance`). No partial dependencies exist.
3. **Third Normal Form (3NF):**
   * No transitive dependencies exist among non-key attributes. For example, `classes` stores `course_id` and `teacher_id` instead of duplicating `course_title` or `teacher_email`; `enrollments` stores `student_id` and `class_id` instead of student names or course codes.

---

## How to Run in MySQL

### Option 1: MySQL Command Line
```bash
mysql -u root -p < schema.sql
mysql -u root -p < seed.sql
mysql -u root -p < queries.sql
```

### Option 2: MySQL Workbench / phpMyAdmin
1. Open `schema.sql` and execute it to create `school_management_db` and all 6 tables.
2. Open `seed.sql` and execute it to populate sample data.
3. Open `queries.sql` and execute the queries to verify `1:N` and `M:N` joins.
