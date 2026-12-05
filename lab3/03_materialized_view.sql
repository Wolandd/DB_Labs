-- ЛР №3, задания 3–4. Месячный отчёт и обновление.

-- 3. Ежемесячная ведомость по группам. Месяц определяется по началу курса.
CREATE MATERIALIZED VIEW monthly_group_results AS
SELECT DATE_TRUNC('month', start_date)::DATE AS study_month,
       group_code, COUNT(*) AS enrollment_count, COUNT(grade) AS graded_count,
       ROUND(AVG(grade), 2) AS average_grade
FROM student_gradebook
GROUP BY study_month, group_code;

SELECT *
FROM monthly_group_results
ORDER BY study_month, group_code;

-- 2.1 и 4. Сравнение обычной ведомости и месячного отчёта после выставления оценки.
BEGIN;

SELECT student_number, course_name, grade, result_status
FROM student_gradebook
WHERE student_number = '0011' AND course_code = 'prog' AND start_date = DATE '2026-11-01';

UPDATE student_results AS sr
SET grade = 4
FROM student_gradebook AS gb
WHERE sr.student_id = gb.student_id AND sr.offering_id = gb.offering_id
    AND gb.student_number = '0011' AND gb.course_code = 'prog'
    AND gb.start_date = DATE '2026-11-01';

SELECT student_number, course_name, grade, result_status
FROM student_gradebook
WHERE student_number = '0011' AND course_code = 'prog' AND start_date = DATE '2026-11-01';

SELECT 'До обновления' AS stage, enrollment_count, graded_count, average_grade
FROM monthly_group_results
WHERE study_month = DATE '2026-11-01' AND group_code = 'study_group_01';

REFRESH MATERIALIZED VIEW monthly_group_results;

SELECT 'После обновления' AS stage, enrollment_count, graded_count, average_grade
FROM monthly_group_results
WHERE study_month = DATE '2026-11-01' AND group_code = 'study_group_01';

ROLLBACK;
