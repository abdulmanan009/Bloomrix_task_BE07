-- ============================================================================
-- Task BE07: Sample Seed Data
-- Run AFTER schema.sql against school_management_db.
-- Rows are inserted in parent-to-child order to respect foreign keys.
-- ============================================================================

USE school_management_db;

-- ----------------------------------------------------------------------------
-- 1. Seed teachers
-- ----------------------------------------------------------------------------
INSERT INTO teachers (
    employee_code, first_name, last_name, email, phone, specialization, bio, hire_date, salary, is_active
) VALUES
    ('TCH-101', 'Amina', 'Khalid', 'amina.khalid@bloomrix.edu', '+92-300-1112233', 'Computer Science', 'Senior instructor specializing in relational databases and backend systems.', '2021-08-15', 95000.00, 1),
    ('TCH-102', 'Bilal', 'Siddiqui', 'bilal.siddiqui@bloomrix.edu', '+92-301-2223344', 'Software Engineering', 'Focuses on PHP, Laravel, and clean architecture.', '2022-01-10', 88000.00, 1),
    ('TCH-103', 'Sara', 'Mehmood', 'sara.mehmood@bloomrix.edu', NULL, 'Mathematics', 'Teaches discrete mathematics and quantitative reasoning.', '2020-03-01', 92000.00, 1),
    ('TCH-104', 'Tariq', 'Javed', 'tariq.javed@bloomrix.edu', '+92-333-4445566', 'Web Development', 'Frontend and API integration specialist.', '2023-09-01', 80000.00, 1);

-- ----------------------------------------------------------------------------
-- 2. Seed students
-- ----------------------------------------------------------------------------
INSERT INTO students (
    roll_number, first_name, last_name, email, phone, date_of_birth, gender, address, is_active
) VALUES
    ('STD-2026-001', 'Abdul', 'Manan', 'abdul.manan@student.bloomrix.edu', '+92-321-5550101', '2003-05-14', 'male', 'House 12, Block B, Model Town, Lahore', 1),
    ('STD-2026-002', 'Fatima', 'Noor', 'fatima.noor@student.bloomrix.edu', '+92-322-5550102', '2004-02-20', 'female', 'Apartment 4B, Gulberg III, Lahore', 1),
    ('STD-2026-003', 'Hamza', 'Raza', 'hamza.raza@student.bloomrix.edu', NULL, '2002-11-08', 'male', 'Street 7, Sector F-10, Islamabad', 1),
    ('STD-2026-004', 'Zainab', 'Ali', 'zainab.ali@student.bloomrix.edu', '+92-345-5550104', '2003-09-30', 'female', 'Plot 19, Clifton Block 5, Karachi', 1),
    ('STD-2026-005', 'Usman', 'Farooq', 'usman.farooq@student.bloomrix.edu', '+92-312-5550105', '2004-07-19', 'male', NULL, 1);

-- ----------------------------------------------------------------------------
-- 3. Seed courses
-- ----------------------------------------------------------------------------
INSERT INTO courses (
    course_code, title, description, credit_hours, tuition_fee, is_active
) VALUES
    ('CS-101', 'Database Fundamentals & MySQL', 'Relational modeling, normalization (1NF-3NF), SQL constraints, and indexing.', 4, 450.00, 1),
    ('CS-202', 'Backend Development with PHP', 'Object-oriented PHP, interfaces, traits, exceptions, and PDO database access.', 3, 400.00, 1),
    ('MATH-105', 'Discrete Mathematics', 'Logic, sets, relations, graph theory, and combinatorics for computing.', 3, 350.00, 1),
    ('WEB-110', 'Modern Web Foundations', 'HTML5, CSS3, JavaScript fundamentals, and responsive UI architecture.', 3, 380.00, 1);

-- ----------------------------------------------------------------------------
-- 4. Seed classes
-- ----------------------------------------------------------------------------
INSERT INTO classes (
    course_id, teacher_id, section_name, academic_term, room_number, schedule_time, max_capacity, is_active
) VALUES
    (1, 1, 'Section A', 'Fall 2026', 'Lab-201', 'Mon/Wed 09:00-10:30', 30, 1),
    (1, 1, 'Section B', 'Fall 2026', 'Lab-202', 'Tue/Thu 11:00-12:30', 25, 1),
    (2, 2, 'Section A', 'Fall 2026', 'Room-104', 'Mon/Wed 14:00-15:30', 35, 1),
    (3, 3, 'Section A', 'Fall 2026', 'Hall-301', 'Tue/Thu 09:00-10:30', 40, 1),
    (4, 4, 'Section A', 'Fall 2026', 'Lab-105', 'Fri 10:00-13:00', 30, 1);

-- ----------------------------------------------------------------------------
-- 5. Seed enrollments (Many-to-Many bridge between students and classes)
-- ----------------------------------------------------------------------------
INSERT INTO enrollments (
    student_id, class_id, enrolled_at, status, final_grade
) VALUES
    (1, 1, '2026-09-01 09:15:00', 'active', NULL),
    (1, 3, '2026-09-01 09:20:00', 'active', NULL),
    (1, 4, '2026-09-01 09:25:00', 'completed', 92.50),
    (2, 1, '2026-09-01 10:00:00', 'active', NULL),
    (2, 5, '2026-09-02 11:10:00', 'active', NULL),
    (3, 2, '2026-09-02 12:30:00', 'active', NULL),
    (3, 3, '2026-09-02 12:45:00', 'dropped', NULL),
    (4, 2, '2026-09-03 08:50:00', 'active', NULL),
    (4, 4, '2026-09-03 09:05:00', 'completed', 88.00),
    (5, 5, '2026-09-04 14:00:00', 'active', NULL);

-- ----------------------------------------------------------------------------
-- 6. Seed student_attendance
-- ----------------------------------------------------------------------------
INSERT INTO student_attendance (
    student_id, class_id, attendance_date, status, remarks
) VALUES
    (1, 1, '2026-09-07', 'present', NULL),
    (2, 1, '2026-09-07', 'present', NULL),
    (1, 1, '2026-09-09', 'late', 'Arrived 10 minutes after start'),
    (2, 1, '2026-09-09', 'absent', 'Medical leave submitted'),
    (1, 3, '2026-09-07', 'present', NULL),
    (3, 2, '2026-09-08', 'present', NULL),
    (4, 2, '2026-09-08', 'excused', 'University event participation'),
    (2, 5, '2026-09-11', 'present', NULL),
    (5, 5, '2026-09-11', 'absent', NULL);
