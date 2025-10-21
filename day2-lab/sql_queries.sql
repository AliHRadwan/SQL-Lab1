-- SOURCE C:/Users/alihr/Downloads/sql_lab.sql

CREATE DATABASE IF NOT EXISTS sql_lab CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

USE sql_lab;

CREATE TABLE students (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  address VARCHAR(100) NOT NULL,
  email VARCHAR(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE subjects (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  description VARCHAR(500) NOT NULL,
  max_score INT NOT NULL DEFAULT 100
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE exams (
  student_id INT,
  subject_id INT,
  score INT NOT NULL DEFAULT 0,
  date_taken DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (student_id, subject_id),
  FOREIGN KEY (student_id) REFERENCES students(id),
  FOREIGN KEY (subject_id) REFERENCES subjects(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE students_numbers (
  id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT,
  phone_number VARCHAR(15) NOT NULL,
  FOREIGN KEY (student_id) REFERENCES students(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE students_subjects (
  student_id INT,
  subject_id INT,
  PRIMARY KEY (student_id, subject_id),
  FOREIGN KEY (student_id) REFERENCES students(id),
  FOREIGN KEY (subject_id) REFERENCES subjects(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

INSERT INTO students (name, address, email)
VALUES
  ('Ali Hamed', 'Cairo, Egypt', 'ali@gmail.com'),
  ('Sayed Adel', 'Sohag, Egypt', 'sayed@gmail.com'),
  ('Ahmed Hassan', 'Alex, Egypt', 'ahmed@gmail.com'),
  ('Mohammed Hany', 'Giza, Egypt', 'mohammed@gmail.com'),
  ('Amany Khaled', 'Suez, Egypt', 'amany@gmail.com');

INSERT INTO students_numbers (student_id, phone_number)
VALUES
  (1, '01001192593'),
  (1, '01141774376'),
  (2, '01055866585'),
  (2, '01455536543'),
  (3, '01025486685'),
  (3, '01154896975'),
  (4, '01054873698'),
  (4, '01147863258'),
  (5, '01588756878'),
  (5, '01155566588');

INSERT INTO subjects (name, description, max_score)
VALUES
  ('C', 'Study C', 100),
  ('CPP', 'Study CPP', 100),
  ('JavaScript', 'Study JavaScript', 50),
  ('HTML', 'Study HTML', 50),
  ('CSS', 'Study CSS', 150);

INSERT INTO students_subjects (student_id, subject_id)
VALUES
  (1, 1),
  (1, 2),
  (2, 3),
  (2, 5),
  (3, 4),
  (3, 5),
  (4, 2),
  (4, 3),
  (5, 1),
  (5, 5);

INSERT INTO exams (student_id, subject_id, score)
VALUES
  (1, 1, 90),
  (1, 2, 95),
  (2, 3, 45),
  (2, 5, 140),
  (3, 4, 49),
  (3, 5, 120),
  (4, 2, 98),
  (4, 3, 50),
  (5, 1, 85),
  (5, 5, 145);


/* ============================================================= */


ALTER TABLE students
ADD COLUMN gender ENUM('male', 'female') NOT NULL;

ALTER TABLE students
ADD COLUMN birth_date DATE NOT NULL DEFAULT '1990-01-01';

ALTER TABLE students
DROP COLUMN name;

ALTER TABLE students
ADD COLUMN first_name VARCHAR(20) NOT NULL,
ADD COLUMN last_name VARCHAR(20) NOT NULL;

ALTER TABLE students
DROP COLUMN address,
DROP COLUMN email;

ALTER TABLE students
ADD COLUMN contact_info JSON NOT NULL;

/* Delete the previous foreign key before creating a new one */
ALTER TABLE students_numbers
DROP FOREIGN KEY students_numbers_ibfk_1;

ALTER TABLE students_numbers
ADD CONSTRAINT fk_students_numbers
FOREIGN KEY (student_id) REFERENCES students(id)
ON DELETE CASCADE;

UPDATE students
SET first_name = 'Ali', last_name = 'Hamed', gender = 'male', birth_date = '1994-10-1'
  WHERE id = 1;

UPDATE students
SET first_name = 'Sayed', last_name = 'Adel', gender = 'male', birth_date = '1995-11-1'
  WHERE id = 2;

UPDATE students
SET first_name = 'Ahmed', last_name = 'Hassan', gender = 'male', birth_date = '1996-12-1'
  WHERE id = 3;

UPDATE students
SET first_name = 'Mohammed', last_name = 'Hany', gender = 'male', birth_date = '1997-09-1'
  WHERE id = 4;

UPDATE students
SET first_name = 'Amany', last_name = 'Khaled', gender = 'female', birth_date = '1998-05-1'
  WHERE id = 5;


UPDATE students
SET contact_info = JSON_OBJECT('address', 'Cairo, Egypt', 'email', 'ali@gmail.com')
  WHERE id = 1;

UPDATE students
SET contact_info = JSON_OBJECT('address', 'Sohag, Egypt', 'email', 'sayed@gmail.com')
  WHERE id = 2;

UPDATE students
SET contact_info = JSON_OBJECT('address', 'Alex, Egypt', 'email', 'ahmed@gmail.com')
  WHERE id = 3;

UPDATE students
SET contact_info = JSON_OBJECT('address', 'Giza, Egypt', 'email', 'mohammed@gmail.com')
  WHERE id = 4;

UPDATE students
SET contact_info = JSON_OBJECT('address', 'Suez, Egypt', 'email', 'amany@gmail.com')
  WHERE id = 5;

SELECT * FROM students;

SELECT * FROM students WHERE gender = 'male';

SELECT phone_number FROM students_numbers
  WHERE student_id = (
    SELECT id FROM students WHERE gender = 'female'
  );

SELECT * FROM students
  WHERE birth_date < '1992-10-01';

SELECT * FROM students
  WHERE gender = 'male' AND birth_date < '1991-10-01';

SELECT name, max_score FROM subjects
  ORDER BY max_score;

SELECT name, max_score FROM subjects
  ORDER BY max_score DESC LIMIT 1;

SELECT first_name FROM students
  WHERE first_name LIKE 'A%';

SELECT COUNT(*) FROM students
  WHERE first_name = 'Mohammed';

SELECT gender, COUNT(*) FROM students
  GROUP BY gender;

SELECT first_name, COUNT(*)
  FROM students
  GROUP BY first_name
  HAVING COUNT(*) > 2;

SELECT students.first_name, subjects.name, exams.score
FROM students JOIN exams
ON students.id = exams.student_id
JOIN subjects
ON exams.subject_id = subjects.id;

DELETE FROM students
  WHERE id IN (
    SELECT student_id FROM exams WHERE score < 50
  );