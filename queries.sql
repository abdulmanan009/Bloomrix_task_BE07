-- ============================================================================
-- Task BE07: Verification & Reporting Queries
-- Demonstrates joins across One-to-Many and Many-to-Many relationships.
-- ============================================================================

USE school_management_db;

-- 1. List all classes with their course title and assigned teacher
SELECT
    cl.id AS class_id,
    c.course_code,
    c.title AS course_title,
    cl.section_name,
    cl.academic_term,
    cl.room_number,
    cl.schedule_time,
    CONCAT(t.first_name, ' ', t.last_name) AS teacher_name
FROM classes cl
INNER JOIN courses c ON cl.course_id = c.id
INNER JOIN teachers t ON cl.teacher_id = t.id
ORDER BY c.course_code, cl.section_name;

-- 2. Show Many-to-Many student enrollments across classes and courses
SELECT
    s.roll_number,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    c.course_code,
    c.title AS course_title,
    cl.section_name,
    e.status AS enrollment_status,
    e.final_grade
FROM enrollments e
INNER JOIN students s ON e.student_id = s.id
INNER JOIN classes cl ON e.class_id = cl.id
INNER JOIN courses c ON cl.course_id = c.id
ORDER BY s.roll_number, c.course_code;

-- 3. Attendance summary per student and class
SELECT
    s.roll_number,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    c.course_code,
    cl.section_name,
    COUNT(sa.id) AS total_sessions,
    SUM(CASE WHEN sa.status = 'present' THEN 1 ELSE 0 END) AS present_count,
    SUM(CASE WHEN sa.status = 'late' THEN 1 ELSE 0 END) AS late_count,
    SUM(CASE WHEN sa.status = 'absent' THEN 1 ELSE 0 END) AS absent_count,
    SUM(CASE WHEN sa.status = 'excused' THEN 1 ELSE 0 END) AS excused_count
FROM student_attendance sa
INNER JOIN students s ON sa.student_id = s.id
INNER JOIN classes cl ON sa.class_id = cl.id
INNER JOIN courses c ON cl.course_id = c.id
GROUP BY s.id, cl.id
ORDER BY s.roll_number, c.course_code;
