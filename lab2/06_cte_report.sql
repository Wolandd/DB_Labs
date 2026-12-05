-- ЛР №2, задание 4. Отчёт по группам.

-- Вопрос руководителя: как различаются успеваемость и назначенная нагрузка групп
-- на проведениях дисциплин, начавшихся осенью 2026 года?
WITH semester_results AS (
    -- 1. Берём записи на проведения, начавшиеся в отчётном периоде.
    SELECT sr.student_id, sr.offering_id, sr.grade, co.total_hours
    FROM student_results AS sr
    JOIN course_offerings AS co ON co.offering_id = sr.offering_id
    WHERE co.start_date >= DATE '2026-09-01'
        AND co.start_date < DATE '2026-12-01'
),
group_results AS (
    -- 2. Сопоставляем группам студентов, а студентам — оценки и часы за период.
    SELECT g.group_code, s.student_id, sr.offering_id, sr.grade, sr.total_hours
    FROM student_groups AS g
    LEFT JOIN students AS s ON s.group_id = g.group_id
    LEFT JOIN semester_results AS sr ON sr.student_id = s.student_id
),
group_metrics AS (
    -- 3. Считаем каждого студента один раз, а каждую запись и оценку отдельно.
    SELECT group_code,
           COUNT(DISTINCT student_id) AS student_count,
           COUNT(offering_id) AS enrollment_count,
           COUNT(grade) AS graded_count,
           SUM(CASE WHEN grade >= 3 THEN 1 ELSE 0 END) AS passed_count,
           SUM(CASE WHEN grade = 2 THEN 1 ELSE 0 END) AS failed_count,
           COUNT(offering_id) - COUNT(grade) AS pending_count,
           AVG(grade) AS average_grade,
           COALESCE(SUM(total_hours), 0) AS student_hours
    FROM group_results
    GROUP BY group_code
)
-- 4. Выводим показатели по всем группам. При нулевом знаменателе доля или среднее остаются NULL.
SELECT group_code, student_count, enrollment_count,
       passed_count, failed_count, pending_count,
       ROUND(average_grade, 2) AS average_grade,
       ROUND(100.0 * passed_count / NULLIF(graded_count, 0), 2) AS pass_rate_percent,
       student_hours,
       ROUND(student_hours::NUMERIC / NULLIF(student_count, 0), 2) AS average_student_hours
FROM group_metrics
ORDER BY pass_rate_percent ASC NULLS LAST,
         average_student_hours DESC NULLS LAST,
         group_code;
