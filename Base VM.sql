CREATE DATABASE IF NOT EXISTS course_management;

USE course_management;

CREATE TABLE teachers 
(
teacher_no INT AUTO_INCREMENT PRIMARY KEY,
teacher_name VARCHAR(100),
phone_no VARCHAR(20)
);

CREATE TABLE courses
(
course_no INT AUTO_INCREMENT PRIMARY KEY,
course_name VARCHAR(100),
start_date DATE,
end_date DATE
);

CREATE TABLE students 
(
student_no INT AUTO_INCREMENT PRIMARY KEY,
teacher_no INT,
course_no INT,
student_name VARCHAR(100),
email VARCHAR(100),
birth_date DATE,
FOREIGN KEY (teacher_no) REFERENCES teachers(teacher_no),
FOREIGN KEY (course_no) REFERENCES courses(course_no)
);

START TRANSACTION;

INSERT INTO teachers (teacher_no, teacher_name, phone_no) 
VALUES
(1, 'Melnyk Anna', '380501234567'),
(2, 'Shevchenko Ivan ', '380679876543'),
(3,'Kovalenko Petro ', '380631112233'),
(4, 'Bondarenko Alla ', '380954455667'),
(5, 'Boyko Serhiy ', '380739988776'),
(6, 'Tkachenko Illya ', '380639786776'),
(7, 'Kravchenko Iryna ', '380936688556');

INSERT INTO courses (course_no, course_name, start_date, end_date) 
VALUES
(101, 'SQL for beginners', '2024-02-01', '2024-03-01'),
(102, 'Python: basic level', '2024-03-05', '2024-04-05'),
(103, 'Web development', '2024-04-10', '2024-06-10'),
(104, 'Data Science', '2024-06-15', '2024-08-15'),
(105, 'Algorithms and Data Structures', '2024-07-01', '2024-08-01');

INSERT INTO students (student_no, teacher_no, course_no, student_name, email, birth_date) VALUES
(1001, 1, 101, ' Anna Ivanova', 'anna@example.com', '2005-05-14'),
(1002, 1, 101, ' Oleg Petrov', 'oleh@example.com', '2004-11-02'),
(1003, 2, 102, ' Kateryna Kovalchuk', 'katya@example.com', '2003-09-21'),
(1004, 2, 102, ' Igor Tkachenko', 'ihor@example.com', '2005-01-10'),
(1005, 3, 103, 'Yulia Oliynyk', 'yulia@example.com', '2004-07-25'),
(1006, 3, 103, 'Maxim Rudenko', 'maksym@example.com', '2005-03-30'),
(1007, 4, 104, 'Svetlana Moroz', 'svitlana@example.com', '2003-12-11'),
(1008, 4, 104, 'Artem Lysenko', 'artem@example.com', '2004-08-19'),
(1009, 5, 105, 'Victoria Kuzmenko', 'vika@example.com', '2005-10-05'),
(1010, 5, 105, 'Olexander Savchuk', 'oleks@example.com', '2003-02-28');

-- Дублікати 
INSERT INTO students (teacher_no, course_no, student_name, email, birth_date)
SELECT teacher_no, course_no, student_name, CONCAT('dup_', email), birth_date
FROM students
LIMIT 3;

COMMIT;

-- Кількість студентів для кожного викладача (без віконних функцій)
SELECT 
  tch.teacher_no,
  tch.teacher_name,
  COUNT(st.student_no) AS student_count
FROM teachers tch
LEFT JOIN students st 
  ON tch.teacher_no = st.teacher_no
GROUP BY tch.teacher_no, tch.teacher_name;

-- Вивести дублюючі записи (по полям крім student_no та email)
SELECT 
teacher_no,
course_no,
student_name,
birth_date,
COUNT(*) AS count_duplicates
FROM students
GROUP BY teacher_no, course_no, student_name, birth_date
HAVING COUNT(*) > 1;

SELECT * 
FROM teachers;

SELECT * 
FROM courses;

SELECT * 
FROM students;

DESCRIBE students;
DESCRIBE teachers;
DESCRIBE courses;

