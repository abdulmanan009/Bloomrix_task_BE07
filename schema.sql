-- ============================================================================
-- Task BE07: Database Fundamentals and MySQL
-- Project:   School Management System (Relational Database Schema)
-- Engine:    MySQL 8.0+ (InnoDB, UTF8MB4)
-- ============================================================================

DROP DATABASE IF EXISTS school_management_db;
CREATE DATABASE school_management_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE school_management_db;

-- ----------------------------------------------------------------------------
-- 1. teachers
-- Stores instructor profiles, credentials, and employment metadata.
-- ----------------------------------------------------------------------------
CREATE TABLE teachers (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    employee_code VARCHAR(20) NOT NULL,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    email VARCHAR(120) NOT NULL,
    phone VARCHAR(20) NULL DEFAULT NULL,
    specialization VARCHAR(100) NOT NULL,
    bio TEXT NULL,
    hire_date DATE NOT NULL,
    salary DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT pk_teachers PRIMARY KEY (id),
    CONSTRAINT uq_teachers_employee_code UNIQUE (employee_code),
    CONSTRAINT uq_teachers_email UNIQUE (email),
    CONSTRAINT chk_teachers_salary CHECK (salary >= 0.00),
    CONSTRAINT chk_teachers_is_active CHECK (is_active IN (0, 1)),

    INDEX idx_teachers_name (last_name, first_name),
    INDEX idx_teachers_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 2. students
-- Stores student profiles and contact information.
-- ----------------------------------------------------------------------------
CREATE TABLE students (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    roll_number VARCHAR(20) NOT NULL,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    email VARCHAR(120) NOT NULL,
    phone VARCHAR(20) NULL DEFAULT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('male', 'female', 'other') NOT NULL,
    address TEXT NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT pk_students PRIMARY KEY (id),
    CONSTRAINT uq_students_roll_number UNIQUE (roll_number),
    CONSTRAINT uq_students_email UNIQUE (email),
    CONSTRAINT chk_students_is_active CHECK (is_active IN (0, 1)),

    INDEX idx_students_name (last_name, first_name),
    INDEX idx_students_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 3. courses
-- Catalog of academic subjects offered by the school.
-- ----------------------------------------------------------------------------
CREATE TABLE courses (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    course_code VARCHAR(20) NOT NULL,
    title VARCHAR(120) NOT NULL,
    description TEXT NULL,
    credit_hours INT UNSIGNED NOT NULL DEFAULT 3,
    tuition_fee DECIMAL(8, 2) NOT NULL DEFAULT 0.00,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_courses PRIMARY KEY (id),
    CONSTRAINT uq_courses_course_code UNIQUE (course_code),
    CONSTRAINT chk_courses_credit_hours CHECK (credit_hours > 0),
    CONSTRAINT chk_courses_tuition_fee CHECK (tuition_fee >= 0.00),
    CONSTRAINT chk_courses_is_active CHECK (is_active IN (0, 1)),

    INDEX idx_courses_title (title),
    INDEX idx_courses_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 4. classes
-- Scheduled sections of a course taught by a teacher in a specific term.
-- One-to-Many: courses (1) -> classes (N)
-- One-to-Many: teachers (1) -> classes (N)
-- ----------------------------------------------------------------------------
CREATE TABLE classes (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    course_id INT UNSIGNED NOT NULL,
    teacher_id INT UNSIGNED NOT NULL,
    section_name VARCHAR(20) NOT NULL,
    academic_term VARCHAR(30) NOT NULL,
    room_number VARCHAR(20) NULL DEFAULT NULL,
    schedule_time VARCHAR(80) NOT NULL,
    max_capacity INT UNSIGNED NOT NULL DEFAULT 30,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_classes PRIMARY KEY (id),
    CONSTRAINT uq_classes_course_term_section UNIQUE (course_id, academic_term, section_name),
    CONSTRAINT fk_classes_course
        FOREIGN KEY (course_id) REFERENCES courses (id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_classes_teacher
        FOREIGN KEY (teacher_id) REFERENCES teachers (id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_classes_max_capacity CHECK (max_capacity > 0),
    CONSTRAINT chk_classes_is_active CHECK (is_active IN (0, 1)),

    INDEX idx_classes_course_id (course_id),
    INDEX idx_classes_teacher_id (teacher_id),
    INDEX idx_classes_term (academic_term)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 5. enrollments
-- Junction table resolving the Many-to-Many relationship between
-- students and classes (and transitively courses).
-- One-to-Many: students (1) -> enrollments (N)
-- One-to-Many: classes (1) -> enrollments (N)
-- ----------------------------------------------------------------------------
CREATE TABLE enrollments (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id INT UNSIGNED NOT NULL,
    class_id INT UNSIGNED NOT NULL,
    enrolled_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status ENUM('active', 'completed', 'dropped') NOT NULL DEFAULT 'active',
    final_grade DECIMAL(5, 2) NULL DEFAULT NULL,

    CONSTRAINT pk_enrollments PRIMARY KEY (id),
    CONSTRAINT uq_enrollments_student_class UNIQUE (student_id, class_id),
    CONSTRAINT fk_enrollments_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_enrollments_class
        FOREIGN KEY (class_id) REFERENCES classes (id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT chk_enrollments_grade CHECK (
        final_grade IS NULL OR (final_grade >= 0.00 AND final_grade <= 100.00)
    ),

    INDEX idx_enrollments_student_id (student_id),
    INDEX idx_enrollments_class_id (class_id),
    INDEX idx_enrollments_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 6. student_attendance
-- Tracks daily attendance per student per class session.
-- One-to-Many: students (1) -> student_attendance (N)
-- One-to-Many: classes (1) -> student_attendance (N)
-- ----------------------------------------------------------------------------
CREATE TABLE student_attendance (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id INT UNSIGNED NOT NULL,
    class_id INT UNSIGNED NOT NULL,
    attendance_date DATE NOT NULL,
    status ENUM('present', 'absent', 'late', 'excused') NOT NULL DEFAULT 'present',
    remarks TEXT NULL,
    recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_student_attendance PRIMARY KEY (id),
    CONSTRAINT uq_attendance_student_class_date UNIQUE (student_id, class_id, attendance_date),
    CONSTRAINT fk_attendance_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_attendance_class
        FOREIGN KEY (class_id) REFERENCES classes (id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    INDEX idx_attendance_student_id (student_id),
    INDEX idx_attendance_class_id (class_id),
    INDEX idx_attendance_date (attendance_date),
    INDEX idx_attendance_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
