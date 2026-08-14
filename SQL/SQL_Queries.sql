CREATE DATABASE student_management;
USE student_management;

SHOW TABLES;

CREATE TABLE Students (
    StudentID INT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Phone VARCHAR(20),
    DateOfBirth DATE,
    Gender VARCHAR(20),
    EnrollmentDate DATE
);

DESCRIBE Students;

SELECT
    COUNT(*) AS total_rows,
    SUM(StudentID IS NULL) AS missing_student_id,
    SUM(FirstName IS NULL) AS missing_first_name,
    SUM(LastName IS NULL) AS missing_last_name,
    SUM(Email IS NULL) AS missing_email,
    SUM(Phone IS NULL) AS missing_phone,
    SUM(DateOfBirth IS NULL) AS missing_dob,
    SUM(Gender IS NULL) AS missing_gender,
    SUM(EnrollmentDate IS NULL) AS missing_enrollment_date
FROM Students;

CREATE TABLE Courses (
    CourseID INT PRIMARY KEY,
    CourseTitle VARCHAR(100) NOT NULL,
    CourseCode VARCHAR(20) UNIQUE NOT NULL,
    Credits INT NOT NULL,
    Department VARCHAR(100) NOT NULL,
    CHECK (Credits > 0)
);

DESCRIBE Courses;

SELECT
    COUNT(*) AS total_rows,
    SUM(CourseID IS NULL) AS missing_course_id,
    SUM(CourseTitle IS NULL) AS missing_title,
    SUM(CourseCode IS NULL) AS missing_code,
    SUM(Credits IS NULL) AS missing_credits,
    SUM(Department IS NULL) AS missing_department
FROM Courses;

CREATE TABLE Enrollments (
    EnrollmentID INT PRIMARY KEY,
    StudentID INT NOT NULL,
    CourseID INT NOT NULL,
    Semester VARCHAR(30) NOT NULL,
    Grade VARCHAR(5),
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Courses(CourseID)
);

DESCRIBE Enrollments;

SELECT
    COUNT(*) AS total_rows,
    SUM(EnrollmentID IS NULL) AS missing_enrollment_id,
    SUM(StudentID IS NULL) AS missing_student_id,
    SUM(CourseID IS NULL) AS missing_course_id,
    SUM(Semester IS NULL) AS missing_semester,
    SUM(Grade IS NULL) AS missing_grade
FROM Enrollments;


CREATE TABLE Attendance (
    AttendanceID INT PRIMARY KEY,
    StudentID INT NOT NULL,
    CourseID INT NOT NULL,
    ClassDate DATE NOT NULL,
    Status VARCHAR(20) NOT NULL,
    FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Courses(CourseID),
    CHECK (Status IN ('Present', 'Absent', 'Late','Excused'))
);

DESCRIBE Attendance;

SELECT
    COUNT(*) AS total_rows,
    SUM(AttendanceID IS NULL) AS missing_attendance_id,
    SUM(StudentID IS NULL) AS missing_student_id,
    SUM(CourseID IS NULL) AS missing_course_id,
    SUM(ClassDate IS NULL) AS missing_date,
    SUM(Status IS NULL) AS missing_status
FROM Attendance;

-- Connect Students with Attendance

SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    a.ClassDate,
    a.Status
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
LIMIT 20;

SELECT COUNT(*) AS Students FROM Students;

SELECT COUNT(*) AS Courses FROM Courses;

SELECT COUNT(*) AS Enrollments FROM Enrollments;

SELECT COUNT(*) AS Attendance FROM Attendance;

SELECT 'Students' AS table_name, COUNT(*) AS total_rows
FROM Students

UNION ALL

SELECT 'Courses', COUNT(*)
FROM Courses

UNION ALL

SELECT 'Enrollments', COUNT(*)
FROM Enrollments

UNION ALL

SELECT 'Attendance', COUNT(*)
FROM Attendance;

SELECT
    StudentID,
    COUNT(*) AS occurrences
FROM Students
GROUP BY StudentID
HAVING COUNT(*) > 1;

SELECT
    CourseID,
    COUNT(*) AS occurrences
FROM Courses
GROUP BY CourseID
HAVING COUNT(*) > 1;

SELECT
    Email,
    COUNT(*) AS occurrences
FROM Students
GROUP BY Email
HAVING COUNT(*) > 1;

SELECT COUNT(*) AS invalid_student_enrollments
FROM Enrollments e
LEFT JOIN Students s
    ON e.StudentID = s.StudentID
WHERE s.StudentID IS NULL;

SELECT COUNT(*) AS invalid_course_enrollments
FROM Enrollments e
LEFT JOIN Courses c
    ON e.CourseID = c.CourseID
WHERE c.CourseID IS NULL;

SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    c.CourseCode,
    c.CourseTitle,
    e.Semester,
    e.Grade
FROM Students s
JOIN Enrollments e
    ON s.StudentID = e.StudentID
JOIN Courses c
    ON e.CourseID = c.CourseID
LIMIT 20;

SELECT
    c.CourseID,
    c.CourseCode,
    c.CourseTitle,
    COUNT(e.StudentID) AS total_students
FROM Courses c
LEFT JOIN Enrollments e
    ON c.CourseID = e.CourseID
GROUP BY
    c.CourseID,
    c.CourseCode,
    c.CourseTitle
ORDER BY total_students DESC;

SELECT
    Status,
    COUNT(*) AS total_records
FROM Attendance
GROUP BY Status;

-- Calculate attendance percentage
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    COUNT(a.AttendanceID) AS total_classes,
    SUM(a.Status = 'Present') AS present_classes,
    ROUND(
        SUM(a.Status = 'Present') * 100.0
        / COUNT(a.AttendanceID),
        2
    ) AS attendance_percentage
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
GROUP BY
    s.StudentID,
    s.FirstName,
    s.LastName
ORDER BY attendance_percentage DESC; 

-- Find students with low attendance 
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    ROUND(
        SUM(a.Status = 'Present') * 100.0
        / COUNT(a.AttendanceID),
        2
    ) AS attendance_percentage
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
GROUP BY
    s.StudentID,
    s.FirstName,
    s.LastName
HAVING attendance_percentage < 75
ORDER BY attendance_percentage;

-- Create a reusable VIEW
CREATE VIEW student_attendance_report AS
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    COUNT(a.AttendanceID) AS total_classes,
    SUM(a.Status = 'Present') AS present_classes,
    ROUND(
        SUM(a.Status = 'Present') * 100.0
        / COUNT(a.AttendanceID),
        2
    ) AS attendance_percentage
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
GROUP BY
    s.StudentID,
    s.FirstName,
    s.LastName;
    
SELECT *
FROM student_attendance_report;


-- Joins
-- Students + Enrollments
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    e.EnrollmentID,
    e.CourseID,
    e.Semester,
    e.Grade
FROM Students s
JOIN Enrollments e
    ON s.StudentID = e.StudentID;

-- Add courses
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    c.CourseCode,
    c.CourseTitle,
    e.Semester,
    e.Grade
FROM Students s
JOIN Enrollments e
    ON s.StudentID = e.StudentID
JOIN Courses c
    ON e.CourseID = c.CourseID;
 
 -- Display join table
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    c.CourseCode,
    c.CourseTitle,
    e.Semester,
    e.Grade
FROM Students s
JOIN Enrollments e
    ON s.StudentID = e.StudentID
JOIN Courses c
    ON e.CourseID = c.CourseID
LIMIT 20;

-- Which courses is a particular student enrolled in?
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    c.CourseCode,
    c.CourseTitle,
    e.Semester,
    e.Grade
FROM Students s
JOIN Enrollments e
    ON s.StudentID = e.StudentID
JOIN Courses c
    ON e.CourseID = c.CourseID
WHERE s.StudentID = 1;

-- Find students enrolled in a particular course
SELECT
    c.CourseCode,
    c.CourseTitle,
    s.StudentID,
    s.FirstName,
    s.LastName
FROM Courses c
JOIN Enrollments e
    ON c.CourseID = e.CourseID
JOIN Students s
    ON e.StudentID = s.StudentID
WHERE c.CourseID = 1;

-- Show ALL courses, including courses with zero students.(LEFT JOIN)
SELECT
    c.CourseID,
    c.CourseCode,
    c.CourseTitle,
    e.StudentID
FROM Courses c
LEFT JOIN Enrollments e
    ON c.CourseID = e.CourseID;

-- How many students are enrolled in each course?(JOIN + aggregation)
SELECT
    c.CourseID,
    c.CourseCode,
    c.CourseTitle,
    COUNT(e.StudentID) AS total_students
FROM Courses c
LEFT JOIN Enrollments e
    ON c.CourseID = e.CourseID
GROUP BY
    c.CourseID,
    c.CourseCode,
    c.CourseTitle
ORDER BY total_students DESC;

 -- connect Attendance
 -- What is the attendance record for each student?
 SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    a.ClassDate,
    a.Status
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
LIMIT 20;

-- Student attendance summary
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    COUNT(a.AttendanceID) AS total_classes,
    SUM(a.Status = 'Present') AS present_classes
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
GROUP BY
    s.StudentID,
    s.FirstName,
    s.LastName;
    
-- Add attendance percentage
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    COUNT(a.AttendanceID) AS total_classes,
    SUM(a.Status = 'Present') AS present_classes,
    ROUND(
        SUM(a.Status = 'Present') * 100.0
        / COUNT(a.AttendanceID),
        2
    ) AS attendance_percentage
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
GROUP BY
    s.StudentID,
    s.FirstName,
    s.LastName
ORDER BY attendance_percentage DESC;

SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    e.EnrollmentID,
    e.CourseID,
    e.Semester,
    e.Grade
FROM Students s
JOIN Enrollments e
    ON s.StudentID = e.StudentID
LIMIT 20;

-- Students + Enrollments + Courses
SELECT 
    s.StudentID,
    s.FirstName,
    s.LastName,
    c.CourseCode,
    c.CourseTitle,
    e.Semester,
    e.Grade
FROM
    Students s
        JOIN
    Enrollments e ON s.StudentID = e.StudentID
        JOIN
    Courses c ON e.CourseID = c.CourseID
LIMIT 20;

-- all courses taken by Student 1
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    c.CourseCode,
    c.CourseTitle,
    e.Semester,
    e.Grade
FROM Students s
JOIN Enrollments e
    ON s.StudentID = e.StudentID
JOIN Courses c
    ON e.CourseID = c.CourseID
WHERE s.StudentID = 1;

-- Who is enrolled in Course 1?
SELECT
    c.CourseCode,
    c.CourseTitle,
    s.StudentID,
    s.FirstName,
    s.LastName,
    e.Semester,
    e.Grade
FROM Courses c
JOIN Enrollments e
    ON c.CourseID = e.CourseID
JOIN Students s
    ON e.StudentID = s.StudentID
WHERE c.CourseID = 1;

-- How many students are enrolled in each course?
SELECT
    c.CourseID,
    c.CourseCode,
    c.CourseTitle,
    COUNT(e.StudentID) AS total_students
FROM Courses c
LEFT JOIN Enrollments e
    ON c.CourseID = e.CourseID
GROUP BY
    c.CourseID,
    c.CourseCode,
    c.CourseTitle
ORDER BY total_students DESC;

SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    c.CourseCode,
    c.CourseTitle,
    e.Semester,
    e.Grade
FROM Students s
JOIN Enrollments e
    ON s.StudentID = e.StudentID
JOIN Courses c
    ON e.CourseID = c.CourseID
LIMIT 20;

-- Connect Students with Attendance
-- the attendance records for each student
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    a.ClassDate,
    a.Status
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
LIMIT 20;

-- Count attendance for each student
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    COUNT(a.AttendanceID) AS total_classes,
    SUM(a.Status = 'Present') AS present_classes
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
GROUP BY
    s.StudentID,
    s.FirstName,
    s.LastName;

-- Calculate attendance percentage
-- Attendance % = Present classes / Total classes × 100
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    COUNT(a.AttendanceID) AS total_classes,
    SUM(a.Status = 'Present') AS present_classes,
    ROUND(
        SUM(a.Status = 'Present') * 100.0
        / COUNT(a.AttendanceID),
        2
    ) AS attendance_percentage
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
GROUP BY
    s.StudentID,
    s.FirstName,
    s.LastName
ORDER BY attendance_percentage DESC;

-- students with low attendance(Suppose the threshold is 75%)
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    ROUND(
        SUM(a.Status = 'Present') * 100.0
        / COUNT(a.AttendanceID),
        2
    ) AS attendance_percentage
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
GROUP BY
    s.StudentID,
    s.FirstName,
    s.LastName
HAVING attendance_percentage < 75
ORDER BY attendance_percentage;

-- What is the attendance rate for each course?
SELECT
    c.CourseID,
    c.CourseCode,
    c.CourseTitle,
    COUNT(a.AttendanceID) AS total_classes,
    SUM(a.Status = 'Present') AS present_classes,
    ROUND(
        SUM(a.Status = 'Present') * 100.0
        / COUNT(a.AttendanceID),
        2
    ) AS attendance_percentage
FROM Courses c
JOIN Attendance a
    ON c.CourseID = a.CourseID
GROUP BY
    c.CourseID,
    c.CourseCode,
    c.CourseTitle
ORDER BY attendance_percentage DESC;

-- Count attendance statuses
SELECT
    Status,
    COUNT(*) AS total
FROM Attendance
GROUP BY Status
ORDER BY total DESC;

-- CRUD operations
-- 1. CREATE — INSERT
INSERT INTO Students
(
    StudentID,
    FirstName,
    LastName,
    Email,
    Phone,
    DateOfBirth,
    Gender,
    EnrollmentDate
)
VALUES
(
    1001,
    'Test',
    'Student',
    'test.student@example.com',
    '9999999999',
    '2000-01-15',
    'Male',
    '2024-06-01'
);

SELECT *
FROM Students
WHERE StudentID = 1001;

-- 2. UPDATE
UPDATE Students
SET Phone = '8888888888'
WHERE StudentID = 1001;

SELECT
    StudentID,
    FirstName,
    LastName,
    Phone
FROM Students
WHERE StudentID = 1001;

-- 3. DELETE
DELETE FROM Students
WHERE StudentID = 1001;

SELECT *
FROM Students
WHERE StudentID = 1001;

SELECT COUNT(*) AS total_students
FROM Students;

-- attendance category for students
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    ROUND(
        SUM(a.Status = 'Present') * 100.0 /
        COUNT(a.AttendanceID),
        2
    ) AS attendance_percentage,
    CASE
        WHEN SUM(a.Status = 'Present') * 100.0 / COUNT(a.AttendanceID) >= 90
            THEN 'Excellent'
        WHEN SUM(a.Status = 'Present') * 100.0 / COUNT(a.AttendanceID) >= 75
            THEN 'Good'
        WHEN SUM(a.Status = 'Present') * 100.0 / COUNT(a.AttendanceID) >= 60
            THEN 'At Risk'
        ELSE 'Critical'
    END AS attendance_category
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
GROUP BY
    s.StudentID,
    s.FirstName,
    s.LastName
ORDER BY attendance_percentage DESC;

-- Subqueries
-- Find students below the overall average attendance
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    ROUND(
        SUM(a.Status = 'Present') * 100.0 /
        COUNT(a.AttendanceID),
        2
    ) AS attendance_percentage
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
GROUP BY
    s.StudentID,
    s.FirstName,
    s.LastName
HAVING attendance_percentage < (
    SELECT AVG(student_attendance)
    FROM (
        SELECT
            SUM(Status = 'Present') * 100.0 / COUNT(*) AS student_attendance
        FROM Attendance
        GROUP BY StudentID
    ) AS attendance_summary
)
ORDER BY attendance_percentage;

-- Which students are taking more courses than the average student?
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    COUNT(e.CourseID) AS total_courses
FROM Students s
JOIN Enrollments e
    ON s.StudentID = e.StudentID
GROUP BY
    s.StudentID,
    s.FirstName,
    s.LastName
HAVING total_courses > (
    SELECT AVG(course_count)
    FROM (
        SELECT COUNT(*) AS course_count
        FROM Enrollments
        GROUP BY StudentID
    ) AS enrollment_summary
)
ORDER BY total_courses DESC;

-- SQL Views
-- 1. Create the view
CREATE VIEW student_attendance_summary AS
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    COUNT(a.AttendanceID) AS total_classes,
    SUM(a.Status = 'Present') AS present_classes,
    SUM(a.Status = 'Absent') AS absent_classes,
    SUM(a.Status = 'Late') AS late_classes,
    ROUND(
        SUM(a.Status = 'Present') * 100.0 /
        COUNT(a.AttendanceID),
        2
    ) AS attendance_percentage
FROM Students s
JOIN Attendance a
    ON s.StudentID = a.StudentID
GROUP BY
    s.StudentID,
    s.FirstName,
    s.LastName;
    
-- Use the view
-- a reusable low-attendance report
SELECT *
FROM student_attendance_summary
WHERE attendance_percentage < 75
ORDER BY attendance_percentage;

-- Check that the view exists
SHOW FULL TABLES
WHERE TABLE_TYPE = 'VIEW';

-- Indexes and query optimization
-- Check existing indexes first
SHOW INDEX FROM Enrollments;
SHOW INDEX FROM Attendance;

-- EXPLAIN
EXPLAIN
SELECT *
FROM Enrollments
WHERE StudentID = 500;

EXPLAIN
SELECT *
FROM Attendance
WHERE StudentID = 500;

EXPLAIN
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    c.CourseCode,
    c.CourseTitle,
    e.Semester,
    e.Grade
FROM Students s
JOIN Enrollments e
    ON s.StudentID = e.StudentID
JOIN Courses c
    ON e.CourseID = c.CourseID
WHERE s.StudentID = 500;

-- EXPLAIN ANALYZE
-- Measure the actual JOIN execution
EXPLAIN ANALYZE
SELECT
    s.StudentID,
    s.FirstName,
    s.LastName,
    c.CourseCode,
    c.CourseTitle,
    e.Semester,
    e.Grade
FROM Students s
JOIN Enrollments e
    ON s.StudentID = e.StudentID
JOIN Courses c
    ON e.CourseID = c.CourseID
WHERE s.StudentID = 500;

-- Test a report query
EXPLAIN ANALYZE
SELECT
    c.CourseID,
    c.CourseCode,
    c.CourseTitle,
    COUNT(e.StudentID) AS total_students
FROM Courses c
LEFT JOIN Enrollments e
    ON c.CourseID = e.CourseID
GROUP BY
    c.CourseID,
    c.CourseCode,
    c.CourseTitle
ORDER BY total_students DESC;

