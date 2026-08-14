# Student Database Management System

A relational database management system built using **MySQL and SQL** to manage student information, courses, enrollments, and attendance.

## 📌 Project Overview

This project demonstrates the design and implementation of a normalized relational database for managing academic information.

The system stores student details, course information, student enrollments, and attendance records. SQL queries are used to perform CRUD operations, generate reports, analyze attendance, and retrieve information across multiple related tables.

## 🛠️ Technologies Used

- MySQL
- SQL
- MySQL Workbench
- Git & GitHub

## 🗂️ Database Structure

The database contains four main tables:

### 1. Students

Stores student information.

**Columns:**
- StudentID — Primary Key
- FirstName
- LastName
- Email — Unique
- Phone
- DateOfBirth
- Gender
- EnrollmentDate

### 2. Courses

Stores course information.

**Columns:**
- CourseID — Primary Key
- CourseTitle
- CourseCode — Unique
- Credits
- Department

### 3. Enrollments

Connects students with courses.

**Columns:**
- EnrollmentID — Primary Key
- StudentID — Foreign Key
- CourseID — Foreign Key
- Semester
- Grade

### 4. Attendance

Stores student attendance records.

**Columns:**
- AttendanceID — Primary Key
- StudentID — Foreign Key
- CourseID — Foreign Key
- ClassDate
- Status

## 🔗 Database Relationships

- One student can have multiple enrollments.
- One course can have multiple enrollments.
- Students and courses have a many-to-many relationship through the `Enrollments` table.
- Attendance is associated with both students and courses.

## 📊 Key Features

- Student information management
- Course management
- Student-course enrollment tracking
- Attendance tracking
- CRUD operations
- Multi-table SQL JOINs
- Attendance percentage calculation
- Low-attendance student identification
- Course enrollment reports
- Course-wise attendance analysis
- SQL CASE statements
- SQL subqueries
- SQL views
- Database constraints
- Indexing
- Query analysis using `EXPLAIN`

## 🔍 SQL Concepts Demonstrated

The project uses:

- `SELECT`
- `INSERT`
- `UPDATE`
- `DELETE`
- `INNER JOIN`
- `LEFT JOIN`
- `GROUP BY`
- `ORDER BY`
- `WHERE`
- `HAVING`
- `COUNT()`
- `SUM()`
- `AVG()`
- `ROUND()`
- `CASE`
- Subqueries
- Views
- Indexes
- Primary Keys
- Foreign Keys
- Unique Constraints
- Check Constraints
- `EXPLAIN`
- `EXPLAIN ANALYZE`

## 📈 Reports

The database can generate reports such as:

1. Students and their enrolled courses
2. Number of students enrolled in each course
3. Student attendance percentage
4. Students with attendance below 75%
5. Attendance statistics by course
6. Attendance status distribution
7. Students taking more courses than the average

## 👁️ SQL Views

The project includes reusable views for attendance reporting:

- `student_attendance_summary`
- `student_attendance_report`

These views simplify repeated attendance-related reporting queries.

## ⚡ Query Optimization

Indexes were created on frequently used foreign-key columns:

- `Enrollments.StudentID`
- `Attendance.StudentID`
- `Attendance.CourseID`

`EXPLAIN` and `EXPLAIN ANALYZE` were used to inspect query execution plans and understand query performance.

> Note: No specific percentage improvement is claimed unless it is measured through a controlled benchmark.

## 🧩 ER Diagram

The database follows a relational structure connecting:

```text
Students
    │
    ├──────────< Enrollments >────────── Courses
    │
    └──────────< Attendance >────────── Courses
