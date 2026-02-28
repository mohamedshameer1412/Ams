-- Attendance Management System schema for XAMPP MariaDB (10.4+)
-- Compatible with phpMyAdmin import and mysql CLI.

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS attendance_records;
DROP TABLE IF EXISTS attendance_sessions;
DROP TABLE IF EXISTS timetable;
DROP TABLE IF EXISTS student_assignments;
DROP TABLE IF EXISTS teacher_assignments;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS teachers;
DROP TABLE IF EXISTS subjects;
DROP TABLE IF EXISTS sections;
DROP TABLE IF EXISTS classes;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS roles;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE roles (
    role_id TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE users (
    user_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    role_id TINYINT UNSIGNED NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(120) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(60) NOT NULL,
    last_name VARCHAR(60) NOT NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles(role_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE classes (
    class_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    class_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE sections (
    section_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    class_id BIGINT UNSIGNED NOT NULL,
    section_name VARCHAR(20) NOT NULL,
    UNIQUE KEY uq_sections_class_section (class_id, section_name),
    CONSTRAINT fk_sections_class FOREIGN KEY (class_id) REFERENCES classes(class_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE subjects (
    subject_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    subject_code VARCHAR(20) NOT NULL UNIQUE,
    subject_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE teachers (
    teacher_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL UNIQUE,
    employee_code VARCHAR(30) NOT NULL UNIQUE,
    CONSTRAINT fk_teachers_user FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE students (
    student_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL UNIQUE,
    admission_no VARCHAR(40) NOT NULL UNIQUE,
    CONSTRAINT fk_students_user FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE teacher_assignments (
    teacher_assignment_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    teacher_id BIGINT UNSIGNED NOT NULL,
    section_id BIGINT UNSIGNED NOT NULL,
    subject_id BIGINT UNSIGNED NOT NULL,
    academic_year VARCHAR(9) NOT NULL,
    assigned_on DATE NOT NULL,
    UNIQUE KEY uq_teacher_assignments (teacher_id, section_id, subject_id, academic_year),
    CONSTRAINT fk_teacher_assignments_teacher FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_teacher_assignments_section FOREIGN KEY (section_id) REFERENCES sections(section_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_teacher_assignments_subject FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE student_assignments (
    student_assignment_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    student_id BIGINT UNSIGNED NOT NULL,
    section_id BIGINT UNSIGNED NOT NULL,
    academic_year VARCHAR(9) NOT NULL,
    roll_number VARCHAR(20) DEFAULT NULL,
    assigned_on DATE NOT NULL,
    UNIQUE KEY uq_student_assignments (student_id, section_id, academic_year),
    UNIQUE KEY uq_roll_per_section (section_id, academic_year, roll_number),
    CONSTRAINT fk_student_assignments_student FOREIGN KEY (student_id) REFERENCES students(student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_student_assignments_section FOREIGN KEY (section_id) REFERENCES sections(section_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE timetable (
    timetable_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    academic_year VARCHAR(9) NOT NULL,
    class_id BIGINT UNSIGNED NOT NULL,
    section_id BIGINT UNSIGNED DEFAULT NULL,
    teacher_id BIGINT UNSIGNED NOT NULL,
    subject_id BIGINT UNSIGNED NOT NULL,
    day_of_week ENUM('MON','TUE','WED','THU','FRI','SAT') NOT NULL,
    period_no TINYINT UNSIGNED NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    UNIQUE KEY uq_timetable_teacher_slot (academic_year, teacher_id, day_of_week, period_no),
    UNIQUE KEY uq_timetable_class_slot (academic_year, class_id, day_of_week, period_no),
    UNIQUE KEY uq_timetable_section_slot (academic_year, section_id, day_of_week, period_no),
    KEY idx_timetable_lookup (academic_year, class_id, section_id, day_of_week, period_no),
    CONSTRAINT fk_timetable_class FOREIGN KEY (class_id) REFERENCES classes(class_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_timetable_section FOREIGN KEY (section_id) REFERENCES sections(section_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_timetable_teacher FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_timetable_subject FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_timetable_time CHECK (start_time < end_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE attendance_sessions (
    attendance_session_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    teacher_assignment_id BIGINT UNSIGNED NOT NULL,
    session_date DATE NOT NULL,
    period_no TINYINT UNSIGNED NOT NULL,
    lock_status ENUM('OPEN','LOCKED') NOT NULL DEFAULT 'OPEN',
    locked_at DATETIME DEFAULT NULL,
    locked_by_user_id BIGINT UNSIGNED DEFAULT NULL,
    created_by_user_id BIGINT UNSIGNED NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_attendance_session (teacher_assignment_id, session_date, period_no),
    KEY idx_attendance_sessions_date (session_date),
    KEY idx_attendance_sessions_teacher_date (teacher_assignment_id, session_date),
    KEY idx_attendance_sessions_lock (lock_status, session_date),
    CONSTRAINT fk_attendance_sessions_teacher_assignment FOREIGN KEY (teacher_assignment_id)
        REFERENCES teacher_assignments(teacher_assignment_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_attendance_sessions_locked_by FOREIGN KEY (locked_by_user_id)
        REFERENCES users(user_id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_attendance_sessions_created_by FOREIGN KEY (created_by_user_id)
        REFERENCES users(user_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE attendance_records (
    attendance_record_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    attendance_session_id BIGINT UNSIGNED NOT NULL,
    student_assignment_id BIGINT UNSIGNED NOT NULL,
    attendance_status ENUM('PRESENT','ABSENT','LATE','EXCUSED') NOT NULL,
    remark VARCHAR(255) DEFAULT NULL,
    marked_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_attendance_records (attendance_session_id, student_assignment_id),
    KEY idx_attendance_records_student (student_assignment_id),
    KEY idx_attendance_records_status (attendance_status),
    CONSTRAINT fk_attendance_records_session FOREIGN KEY (attendance_session_id)
        REFERENCES attendance_sessions(attendance_session_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_attendance_records_student_assignment FOREIGN KEY (student_assignment_id)
        REFERENCES student_assignments(student_assignment_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE OR REPLACE VIEW v_student_attendance_monthly AS
SELECT
    ar.student_assignment_id,
    ta.subject_id,
    ta.teacher_id,
    YEAR(s.session_date) AS report_year,
    MONTH(s.session_date) AS report_month,
    COUNT(*) AS total_sessions,
    SUM(CASE WHEN ar.attendance_status IN ('PRESENT','LATE') THEN 1 ELSE 0 END) AS attended_sessions,
    ROUND(
        (SUM(CASE WHEN ar.attendance_status IN ('PRESENT','LATE') THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0)) * 100,
        2
    ) AS attendance_percentage
FROM attendance_records ar
JOIN attendance_sessions s ON s.attendance_session_id = ar.attendance_session_id
JOIN teacher_assignments ta ON ta.teacher_assignment_id = s.teacher_assignment_id
GROUP BY ar.student_assignment_id, ta.subject_id, ta.teacher_id, YEAR(s.session_date), MONTH(s.session_date);

CREATE TABLE IF NOT EXISTS password_resets (
    password_reset_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    token_hash CHAR(64) NOT NULL,
    requested_at DATETIME NOT NULL,
    expires_at DATETIME NOT NULL,
    used_at DATETIME DEFAULT NULL,
    KEY idx_password_resets_user (user_id),
    KEY idx_password_resets_expires (expires_at),
    UNIQUE KEY uq_password_resets_token_hash (token_hash),
    CONSTRAINT fk_password_resets_user FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
