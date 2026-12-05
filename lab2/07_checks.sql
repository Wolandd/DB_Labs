-- ЛР №2, задание 1.1. Проверка данных.

-- Ожидаемые количества после data.sql и 01_data.sql: 5, 30, 6, 8, 12, 80.
SELECT 'student_groups' AS table_name, COUNT(*) AS row_count FROM student_groups
UNION ALL
SELECT 'students', COUNT(*) FROM students
UNION ALL
SELECT 'teachers', COUNT(*) FROM teachers
UNION ALL
SELECT 'courses', COUNT(*) FROM courses
UNION ALL
SELECT 'course_offerings', COUNT(*) FROM course_offerings
UNION ALL
SELECT 'student_results', COUNT(*) FROM student_results;

-- Три состояния: 11 без оценки, 13 двоек, 56 успешных. Границы оценок: 2 и 5.
SELECT CASE
           WHEN grade IS NULL THEN 'Оценка не выставлена'
           WHEN grade = 2 THEN 'Неудовлетворительно'
           ELSE 'Сдано'
       END AS learning_state,
       COUNT(*) AS result_count, MIN(grade) AS min_grade, MAX(grade) AS max_grade
FROM student_results
GROUP BY learning_state
ORDER BY learning_state;

-- Повторное прохождение одной дисциплины в разных проведениях.
SELECT s.student_number, c.course_code, COUNT(*) AS offering_count
FROM student_results AS sr
JOIN students AS s ON s.student_id = sr.student_id
JOIN course_offerings AS co ON co.offering_id = sr.offering_id
JOIN courses AS c ON c.course_id = co.course_id
GROUP BY s.student_number, c.course_code
HAVING COUNT(*) > 1
ORDER BY s.student_number, c.course_code;
