-- ЛР №3, задания 2.1–2.3. Представления.

-- 2.1. Ведомость по дисциплинам.
CREATE VIEW student_gradebook AS
SELECT sr.student_id, sr.offering_id, s.student_number, s.last_name, s.first_name,
       g.group_code, c.course_code, c.course_name,
       t.last_name AS teacher_last_name, t.first_name AS teacher_first_name,
       co.start_date, sr.grade,
       CASE
           WHEN sr.grade IS NULL THEN 'Оценка не выставлена'
           WHEN sr.grade = 2 THEN 'Не сдано'
           ELSE 'Сдано'
       END AS result_status
FROM student_results AS sr
JOIN students AS s ON s.student_id = sr.student_id
JOIN student_groups AS g ON g.group_id = s.group_id
JOIN course_offerings AS co ON co.offering_id = sr.offering_id
JOIN courses AS c ON c.course_id = co.course_id
JOIN teachers AS t ON t.teacher_id = co.teacher_id;

-- 2.2. Средний балл по дисциплинам из ЛР №2.
CREATE VIEW course_grade_stats AS
SELECT c.course_code, c.course_name, COUNT(sr.grade) AS graded_count,
       AVG(sr.grade) AS average_grade
FROM courses AS c
LEFT JOIN course_offerings AS co ON co.course_id = c.course_id
LEFT JOIN student_results AS sr ON sr.offering_id = co.offering_id
GROUP BY c.course_code, c.course_name;

SELECT course_name, graded_count, ROUND(average_grade, 2) AS average_grade
FROM course_grade_stats
WHERE graded_count >= 3 AND average_grade >= 4
ORDER BY course_name;

-- 2.3. Через это представление можно исправлять положительные оценки.
CREATE VIEW passed_results AS
SELECT student_id, offering_id, grade
FROM student_results
WHERE grade >= 3
WITH CHECK OPTION;

BEGIN;

UPDATE passed_results
SET grade = 4
WHERE student_id = 1 AND offering_id = 1
RETURNING student_id, offering_id, grade;

ROLLBACK;
