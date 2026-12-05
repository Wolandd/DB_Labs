-- ЛР №2, задания 2.1–2.2. Соединения и группировки.

-- 2.1.1. Ведомость октябрьского проведения «Баз данных» в 2026 году.
-- Возвращает студентов, их группы, преподавателя, даты, оценки и состояния обучения.
SELECT s.student_number,
       s.last_name AS student_last_name,
       s.first_name AS student_first_name,
       g.group_code,
       c.course_name,
       t.last_name AS teacher_last_name,
       t.first_name AS teacher_first_name,
       co.start_date,
       co.end_date,
       sr.grade,
       CASE
           WHEN sr.grade IS NULL THEN 'Оценка не выставлена'
           WHEN sr.grade = 2 THEN 'Неудовлетворительно'
           ELSE 'Сдано'
       END AS learning_state
FROM student_results AS sr
JOIN students AS s ON s.student_id = sr.student_id
JOIN student_groups AS g ON g.group_id = s.group_id
JOIN course_offerings AS co ON co.offering_id = sr.offering_id
JOIN courses AS c ON c.course_id = co.course_id
JOIN teachers AS t ON t.teacher_id = co.teacher_id
WHERE c.course_code = 'db' AND co.start_date = DATE '2026-10-01'
ORDER BY s.student_number;

-- 2.1.2. Поиск студентов, ещё не записанных ни на одно проведение дисциплины.
-- Возвращает номера, имена и группы; отсутствие проверяется по ключу результата, а не оценке.
SELECT s.student_number, s.last_name, s.first_name, g.group_code
FROM students AS s
JOIN student_groups AS g ON g.group_id = s.group_id
LEFT JOIN student_results AS sr ON sr.student_id = s.student_id
WHERE sr.student_id IS NULL
ORDER BY s.student_number;

-- 2.1.3. Студенты группы study_group_03 с двойками на проведениях, начавшихся в октябре 2026 года.
-- Возвращает студента, группу, дисциплину, дату начала и неудовлетворительную оценку.
SELECT s.student_number, s.last_name, s.first_name,
       g.group_code, c.course_name, co.start_date, sr.grade
FROM students AS s
JOIN student_groups AS g ON g.group_id = s.group_id
JOIN student_results AS sr ON sr.student_id = s.student_id
JOIN course_offerings AS co ON co.offering_id = sr.offering_id
JOIN courses AS c ON c.course_id = co.course_id
WHERE g.group_code = 'study_group_03'
    AND sr.grade = 2
    AND co.start_date >= DATE '2026-10-01'
    AND co.start_date < DATE '2026-11-01'
ORDER BY s.student_number, c.course_code;

-- 2.2.1. Численность каждой учебной группы для планирования занятий.
-- Возвращает количество студентов, включая ноль у пустой группы.
SELECT g.group_code, COUNT(s.student_id) AS student_count
FROM student_groups AS g
LEFT JOIN students AS s ON s.group_id = g.group_id
GROUP BY g.group_id, g.group_code
ORDER BY g.group_code;

-- 2.2.2. Дисциплины со средней оценкой не ниже 4 и минимум тремя выставленными оценками.
-- Возвращает число оценок и средний балл за все проведения; NULL не участвуют в расчёте.
SELECT c.course_code, c.course_name,
       COUNT(sr.grade) AS graded_result_count,
       AVG(sr.grade) AS average_grade
FROM courses AS c
JOIN course_offerings AS co ON co.course_id = c.course_id
JOIN student_results AS sr ON sr.offering_id = co.offering_id
GROUP BY c.course_id, c.course_code, c.course_name
HAVING COUNT(sr.grade) >= 3 AND AVG(sr.grade) >= 4
ORDER BY average_grade DESC, c.course_code;

-- 2.2.3. Сравнение объёма проведений, начавшихся в каждом месяце осени 2026 года.
-- Возвращает число проведений и их полную сумму часов, отнесённую к месяцу начала.
SELECT EXTRACT(MONTH FROM co.start_date) AS month_number,
       COUNT(co.offering_id) AS offering_count,
       SUM(co.total_hours) AS total_hours
FROM course_offerings AS co
WHERE co.start_date >= DATE '2026-09-01'
    AND co.start_date < DATE '2026-12-01'
GROUP BY EXTRACT(MONTH FROM co.start_date)
ORDER BY month_number;
