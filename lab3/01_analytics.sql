-- ЛР №3, задания 1.1–1.3. Аналитические запросы.

-- 1.1. Рейтинг студентов внутри учебной группы по среднему баллу.
WITH student_averages AS (
    SELECT s.student_id, s.student_number, s.last_name, s.first_name,
           s.group_id, AVG(sr.grade) AS average_grade
    FROM students AS s
    LEFT JOIN student_results AS sr ON sr.student_id = s.student_id
    GROUP BY s.student_id
)
SELECT g.group_code, sa.student_number, sa.last_name, sa.first_name,
       ROUND(sa.average_grade, 2) AS average_grade,
       CASE WHEN sa.average_grade IS NOT NULL THEN
           DENSE_RANK() OVER (
               PARTITION BY sa.group_id
               ORDER BY sa.average_grade DESC NULLS LAST
           )
       END AS group_rank
FROM student_averages AS sa
JOIN student_groups AS g ON g.group_id = sa.group_id
ORDER BY g.group_code, group_rank NULLS LAST, sa.student_number;

-- 1.2. Интервал между началами курсов, на которые записан студент.
WITH enrollment_dates AS (
    SELECT s.student_number, c.course_name, co.offering_id, co.start_date,
           LAG(co.start_date) OVER (
               PARTITION BY s.student_id
               ORDER BY co.start_date, co.offering_id
           ) AS previous_start_date
    FROM student_results AS sr
    JOIN students AS s ON s.student_id = sr.student_id
    JOIN course_offerings AS co ON co.offering_id = sr.offering_id
    JOIN courses AS c ON c.course_id = co.course_id
)
SELECT student_number, course_name, offering_id, start_date, previous_start_date,
       start_date - previous_start_date AS days_since_previous
FROM enrollment_dates
ORDER BY student_number, start_date, offering_id;

-- 1.3. Доля каждого курса в назначенной нагрузке студента.
WITH student_load AS (
    SELECT s.student_number, c.course_name, co.offering_id, co.start_date,
           co.total_hours AS offering_hours,
           SUM(co.total_hours) OVER (PARTITION BY s.student_id) AS student_hours
    FROM student_results AS sr
    JOIN students AS s ON s.student_id = sr.student_id
    JOIN course_offerings AS co ON co.offering_id = sr.offering_id
    JOIN courses AS c ON c.course_id = co.course_id
)
SELECT student_number, course_name, offering_id, start_date,
       offering_hours, student_hours,
       ROUND(100.0 * offering_hours / student_hours, 2) AS share_percent
FROM student_load
ORDER BY student_number, start_date, offering_id;
