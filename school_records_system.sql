-- =============================================
   School Student Records Management System
   Complete Database Implementation
-- =============================================

  -- Create the database
CREATE DATABASE IF NOT EXISTS school_records_system;
USE school_records_system;

-- =============================================
-- Table 1: schools - Stores school information
-- =============================================
CREATE TABLE schools (
    school_id INT AUTO_INCREMENT PRIMARY KEY,
    school_name VARCHAR(100) NOT NULL UNIQUE,
    address VARCHAR(200) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100),
    principal_name VARCHAR(100),
    established_year INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- Table 2: departments - Academic departments
-- =============================================
CREATE TABLE departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(50) NOT NULL UNIQUE,
    department_code VARCHAR(10) NOT NULL UNIQUE,
    school_id INT NOT NULL,
    head_of_department VARCHAR(100),
    budget DECIMAL(12,2),
    FOREIGN KEY (school_id) REFERENCES schools(school_id) ON DELETE CASCADE
);

-- =============================================
-- Table 3: teachers - Teaching staff information
-- =============================================
CREATE TABLE teachers (
    teacher_id INT AUTO_INCREMENT PRIMARY KEY,
    national_id VARCHAR(20) UNIQUE NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male', 'Female', 'Other') NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    hire_date DATE NOT NULL,
    salary DECIMAL(10,2),
    department_id INT NOT NULL,
    qualification VARCHAR(100),
    specialization VARCHAR(100),
    status ENUM('Active', 'On Leave', 'Retired') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE RESTRICT
);

-- =============================================
-- Table 4: students - Student personal information
-- =============================================
CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    student_code VARCHAR(20) UNIQUE NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male', 'Female', 'Other') NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    address TEXT,
    enrollment_date DATE NOT NULL,
    graduation_date DATE,
    status ENUM('Active', 'Graduated', 'Transferred', 'Suspended') DEFAULT 'Active',
    guardian_name VARCHAR(100),
    guardian_phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- Table 5: courses - Course catalog
-- =============================================
CREATE TABLE courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_code VARCHAR(20) UNIQUE NOT NULL,
    course_name VARCHAR(100) NOT NULL,
    description TEXT,
    credits INT NOT NULL CHECK (credits > 0),
    department_id INT NOT NULL,
    level ENUM('Beginner', 'Intermediate', 'Advanced') DEFAULT 'Beginner',
    is_elective BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE CASCADE
);

-- =============================================
-- Table 6: classes - Class instances for each semester
-- =============================================
CREATE TABLE classes (
    class_id INT AUTO_INCREMENT PRIMARY KEY,
    class_code VARCHAR(20) UNIQUE NOT NULL,
    course_id INT NOT NULL,
    teacher_id INT NOT NULL,
    semester ENUM('Fall', 'Spring', 'Summer') NOT NULL,
    academic_year YEAR NOT NULL,
    schedule VARCHAR(100), -- e.g., "Mon-Wed-Fri 10:00-11:00"
    room_number VARCHAR(20),
    max_capacity INT DEFAULT 30,
    current_enrollment INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES courses(course_id) ON DELETE CASCADE,
    FOREIGN KEY (teacher_id) REFERENCES teachers(teacher_id) ON DELETE RESTRICT
);

-- =============================================
-- Table 7: enrollments - Student course registrations
-- Many-to-Many relationship between students and classes
-- =============================================
CREATE TABLE enrollments (
    enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    class_id INT NOT NULL,
    enrollment_date DATE NOT NULL,
    enrollment_status ENUM('Enrolled', 'Dropped', 'Completed') DEFAULT 'Enrolled',
    final_grade DECIMAL(4,2) CHECK (final_grade BETWEEN 0 AND 100),
    grade_letter CHAR(2),
    credits_earned INT,
    UNIQUE KEY unique_student_class (student_id, class_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
    FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE CASCADE
);

-- =============================================
-- Table 8: assignments - Course assignments
-- =============================================
CREATE TABLE assignments (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    class_id INT NOT NULL,
    assignment_name VARCHAR(100) NOT NULL,
    description TEXT,
    due_date DATETIME NOT NULL,
    max_score DECIMAL(5,2) NOT NULL,
    weight DECIMAL(4,2) NOT NULL CHECK (weight BETWEEN 0 AND 100), -- Percentage of final grade
    assignment_type ENUM('Homework', 'Quiz', 'Project', 'Exam', 'Presentation') DEFAULT 'Homework',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE CASCADE
);

-- =============================================
-- Table 9: grades - Individual assignment grades
-- =============================================
CREATE TABLE grades (
    grade_id INT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id INT NOT NULL,
    assignment_id INT NOT NULL,
    score DECIMAL(5,2) NOT NULL CHECK (score >= 0),
    percentage DECIMAL(5,2) CHECK (percentage BETWEEN 0 AND 100),
    feedback TEXT,
    submitted_date DATETIME,
    graded_date DATETIME,
    status ENUM('Submitted', 'Graded', 'Late', 'Missing') DEFAULT 'Submitted',
    UNIQUE KEY unique_enrollment_assignment (enrollment_id, assignment_id),
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id) ON DELETE CASCADE,
    FOREIGN KEY (assignment_id) REFERENCES assignments(assignment_id) ON DELETE CASCADE
);

-- =============================================
-- Table 10: attendance - Student attendance records
-- =============================================
CREATE TABLE attendance (
    attendance_id INT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id INT NOT NULL,
    class_date DATE NOT NULL,
    status ENUM('Present', 'Absent', 'Late', 'Excused') DEFAULT 'Present',
    notes TEXT,
    recorded_by INT NOT NULL,
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id) ON DELETE CASCADE,
    FOREIGN KEY (recorded_by) REFERENCES teachers(teacher_id) ON DELETE RESTRICT
);

-- =============================================
-- Table 11: student_fees - Fee payment records
-- =============================================
CREATE TABLE student_fees (
    fee_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    fee_type ENUM('Tuition', 'Library', 'Laboratory', 'Sports', 'Other') DEFAULT 'Tuition',
    amount_due DECIMAL(8,2) NOT NULL CHECK (amount_due >= 0),
    amount_paid DECIMAL(8,2) DEFAULT 0 CHECK (amount_paid >= 0),
    due_date DATE NOT NULL,
    paid_date DATE,
    payment_method ENUM('Cash', 'Card', 'Bank Transfer', 'Online') DEFAULT 'Cash',
    status ENUM('Pending', 'Paid', 'Overdue', 'Cancelled') DEFAULT 'Pending',
    receipt_number VARCHAR(50) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE
);

-- =============================================
-- Indexes for performance optimization
-- =============================================

-- Indexes for students table
CREATE INDEX idx_student_name ON students(first_name, last_name);
CREATE INDEX idx_student_status ON students(status);
CREATE INDEX idx_student_enrollment ON students(enrollment_date);

-- Indexes for teachers table
CREATE INDEX idx_teacher_name ON teachers(first_name, last_name);
CREATE INDEX idx_teacher_department ON teachers(department_id);

-- Indexes for enrollments table
CREATE INDEX idx_enrollment_student ON enrollments(student_id);
CREATE INDEX idx_enrollment_class ON enrollments(class_id);
CREATE INDEX idx_enrollment_status ON enrollments(enrollment_status);

-- Indexes for grades table
CREATE INDEX idx_grade_enrollment ON grades(enrollment_id);
CREATE INDEX idx_grade_assignment ON grades(assignment_id);

-- Indexes for attendance table
CREATE INDEX idx_attendance_enrollment ON attendance(enrollment_id);
CREATE INDEX idx_attendance_date ON attendance(class_date);

-- Indexes for student_fees table
CREATE INDEX idx_fee_student ON student_fees(student_id);
CREATE INDEX idx_fee_status ON student_fees(status);
CREATE INDEX idx_fee_due_date ON student_fees(due_date);

-- =============================================
-- Sample Data Insertion (Optional)
-- =============================================

-- Insert sample school
INSERT INTO schools (school_name, address, phone, email, principal_name, established_year) VALUES
('Greenwood High School', '123 Education Street, Academic City', '+1-555-0101', 'admin@greenwood.edu', 'Dr. Robert Johnson', 1995);

-- Insert sample departments
INSERT INTO departments (department_name, department_code, school_id, head_of_department) VALUES
('Mathematics', 'MATH', 1, 'Dr. Alice Brown'),
('Science', 'SCI', 1, 'Dr. Michael Chen'),
('Languages', 'LANG', 1, 'Prof. Sarah Wilson'),
('Computer Science', 'CS', 1, 'Dr. James Miller');

-- Insert sample teachers
INSERT INTO teachers (national_id, first_name, last_name, date_of_birth, gender, email, phone, hire_date, salary, department_id, qualification, specialization) VALUES
('T001', 'Alice', 'Brown', '1980-05-15', 'Female', 'alice.brown@greenwood.edu', '+1-555-1001', '2010-08-15', 65000.00, 1, 'PhD in Mathematics', 'Algebra'),
('T002', 'Michael', 'Chen', '1975-12-20', 'Male', 'michael.chen@greenwood.edu', '+1-555-1002', '2008-03-01', 70000.00, 2, 'PhD in Physics', 'Quantum Mechanics'),
('T003', 'Sarah', 'Wilson', '1982-08-10', 'Female', 'sarah.wilson@greenwood.edu', '+1-555-1003', '2015-01-10', 60000.00, 3, 'MA in English Literature', 'Modern Literature'),
('T004', 'James', 'Miller', '1978-03-25', 'Male', 'james.miller@greenwood.edu', '+1-555-1004', '2012-09-05', 68000.00, 4, 'PhD in Computer Science', 'Artificial Intelligence');

-- Insert sample students
INSERT INTO students (student_code, first_name, last_name, date_of_birth, gender, email, phone, address, enrollment_date, guardian_name, guardian_phone) VALUES
('S2024001', 'John', 'Davis', '2005-03-15', 'Male', 'john.davis@student.greenwood.edu', '+1-555-2001', '456 Student Ave, Academic City', '2024-09-01', 'Robert Davis', '+1-555-3001'),
('S2024002', 'Emma', 'Garcia', '2005-07-22', 'Female', 'emma.garcia@student.greenwood.edu', '+1-555-2002', '789 Learning St, Academic City', '2024-09-01', 'Maria Garcia', '+1-555-3002'),
('S2024003', 'Alex', 'Thompson', '2005-11-30', 'Male', 'alex.thompson@student.greenwood.edu', '+1-555-2003', '321 Knowledge Rd, Academic City', '2024-09-01', 'Lisa Thompson', '+1-555-3003'),
('S2024004', 'Sophia', 'Lee', '2005-01-18', 'Female', 'sophia.lee@student.greenwood.edu', '+1-555-2004', '654 Wisdom Blvd, Academic City', '2024-09-01', 'David Lee', '+1-555-3004');

-- Insert sample courses
INSERT INTO courses (course_code, course_name, description, credits, department_id, level, is_elective) VALUES
('MATH101', 'Algebra I', 'Fundamental concepts of algebra including equations and functions', 4, 1, 'Beginner', FALSE),
('SCI201', 'Physics I', 'Introduction to mechanics, energy, and motion', 4, 2, 'Beginner', FALSE),
('ENG101', 'English Composition', 'Development of writing and critical thinking skills', 3, 3, 'Beginner', FALSE),
('CS101', 'Introduction to Programming', 'Basic programming concepts using Python', 4, 4, 'Beginner', FALSE),
('CS301', 'Web Development', 'Building dynamic websites using modern technologies', 3, 4, 'Intermediate', TRUE);

-- =============================================
-- Database Verification Queries
-- =============================================

-- Show all tables in the database
SHOW TABLES;

-- Display table structures
DESCRIBE schools;
DESCRIBE departments;
DESCRIBE teachers;
DESCRIBE students;
DESCRIBE courses;
DESCRIBE classes;
DESCRIBE enrollments;
DESCRIBE assignments;
DESCRIBE grades;
DESCRIBE attendance;
DESCRIBE student_fees;

-- Count records in each table
SELECT 'Schools' as table_name, COUNT(*) as record_count FROM schools
UNION ALL SELECT 'Departments', COUNT(*) FROM departments
UNION ALL SELECT 'Teachers', COUNT(*) FROM teachers
UNION ALL SELECT 'Students', COUNT(*) FROM students
UNION ALL SELECT 'Courses', COUNT(*) FROM courses;
