-- ЛР №2, задания 3.1–3.4. Подзапросы.

-- 3.1. Поиск оценок выше средней в своей учебной группе на том же проведении дисциплины.
-- Возвращает студента и его результат; среднее рассчитывается по выставленным оценкам этой группы.
SELECT s.student_number, s.last_name, s.first_name,
       g.group_code, c.course_name, co.start_date, sr.grade
FROM student_results AS sr
JOIN students AS s ON s.student_id = sr.student_id
JOIN student_groups AS g ON g.group_id = s.group_id
JOIN course_offerings AS co ON co.offering_id = sr.offering_id
JOIN courses AS c ON c.course_id = co.course_id
WHERE sr.grade IS NOT NULL
    AND sr.grade > (
        SELECT AVG(group_result.grade)
        FROM student_results AS group_result
        JOIN students AS group_student ON group_student.student_id = group_result.student_id
        WHERE group_student.group_id = s.group_id
            AND group_result.offering_id = sr.offering_id
    )
ORDER BY g.group_code, s.student_number, co.start_date, c.course_code;

-- 3.2. Преподаватели с хотя бы одним проведением объёмом более 72 часов, начавшимся осенью 2026 года.
-- EXISTS проверяет наличие такого проведения и возвращает каждого преподавателя один раз.
SELECT t.teacher_id, t.last_name, t.first_name, t.middle_name
FROM teachers AS t
WHERE EXISTS (
    SELECT 1
    FROM course_offerings AS co
    WHERE co.teacher_id = t.teacher_id
        AND co.total_hours > 72
        AND co.start_date >= DATE '2026-09-01'
        AND co.start_date < DATE '2026-12-01'
)
ORDER BY t.last_name, t.first_name, t.teacher_id;

-- 3.3. Студенты, ни разу не сдавшие «Базы данных», включая тех, кто не записывался на дисциплину.
-- NOT EXISTS проверяет отсутствие успешного результата: двойка и NULL не означают сдачу.
SELECT s.student_number, s.last_name, s.first_name, g.group_code
FROM students AS s
JOIN student_groups AS g ON g.group_id = s.group_id
WHERE NOT EXISTS (
    SELECT 1
    FROM student_results AS sr
    JOIN course_offerings AS co ON co.offering_id = sr.offering_id
    JOIN courses AS c ON c.course_id = co.course_id
    WHERE sr.student_id = s.student_id
        AND c.course_code = 'db'
        AND sr.grade >= 3
)
ORDER BY s.student_number;

-- 3.4. Индивидуальное количество неудовлетворительных результатов каждого студента.
-- Коррелированный подзапрос возвращает число двоек, включая ноль при их отсутствии; NULL не учитываются.
SELECT s.student_number, s.last_name, s.first_name, g.group_code,
       (
           SELECT COUNT(sr.offering_id)
           FROM student_results AS sr
           WHERE sr.student_id = s.student_id AND sr.grade = 2
       ) AS failed_result_count
FROM students AS s
JOIN student_groups AS g ON g.group_id = s.group_id
ORDER BY failed_result_count DESC, s.student_number;
