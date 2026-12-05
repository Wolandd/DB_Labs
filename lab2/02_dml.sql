-- ЛР №2, задание 1.2. Изменение данных.

-- Каждый пример выполняется целиком и откатывает свои изменения.

-- 1. Новый студент и две связанные записи об обучении.
BEGIN;

INSERT INTO students (student_number, last_name, first_name, middle_name, group_id)
SELECT 'LAB2_INSERT', 'Белов', 'Александр', 'Ильич', group_id
FROM student_groups
WHERE group_code = 'study_group_04';

INSERT INTO student_results (student_id, offering_id, grade)
SELECT s.student_id, co.offering_id, NULL
FROM students AS s
CROSS JOIN course_offerings AS co
JOIN courses AS c ON c.course_id = co.course_id
WHERE s.student_number = 'LAB2_INSERT'
    AND co.start_date = DATE '2026-11-01'
    AND c.course_code IN ('prog', 'math')
RETURNING student_id, offering_id, grade;

ROLLBACK;

-- 2. Выставление оценки: состояние меняется с NULL на «сдано».
BEGIN;

UPDATE student_results
SET grade = 4
WHERE student_id = (
    SELECT student_id FROM students WHERE student_number = '0011'
)
    AND offering_id = (
        SELECT co.offering_id
        FROM course_offerings AS co
        JOIN courses AS c ON c.course_id = co.course_id
        WHERE c.course_code = 'prog' AND co.start_date = DATE '2026-11-01'
    )
    AND grade IS NULL
RETURNING student_id, offering_id, grade;

ROLLBACK;

-- 3. Добавление четырёх часов практики ко всем проведениям октября 2026 года.
BEGIN;

SELECT offering_id, total_hours
FROM course_offerings
WHERE start_date >= DATE '2026-10-01' AND start_date < DATE '2026-11-01'
ORDER BY offering_id;

UPDATE course_offerings
SET total_hours = total_hours + 4
WHERE start_date >= DATE '2026-10-01' AND start_date < DATE '2026-11-01'
RETURNING offering_id, total_hours;

ROLLBACK;

-- 4. Сначала удаляются зависимые результаты, затем студент; после отката всё восстановится.
BEGIN;

DELETE FROM student_results
WHERE student_id = (
    SELECT student_id FROM students WHERE student_number = '0011'
)
RETURNING student_id, offering_id;

DELETE FROM students
WHERE student_number = '0011'
RETURNING student_id, student_number;

ROLLBACK;

SELECT s.student_number, COUNT(sr.offering_id) AS results_after_rollback
FROM students AS s
LEFT JOIN student_results AS sr ON sr.student_id = s.student_id
WHERE s.student_number = '0011'
GROUP BY s.student_number;

-- 5. Проверка ROLLBACK: исправление имени и отчества отменяется.
SELECT student_number, first_name, middle_name
FROM students
WHERE student_number = '0030';

BEGIN;

UPDATE students
SET first_name = 'Вера', middle_name = NULL
WHERE student_number = '0030'
RETURNING student_number, first_name, middle_name;

ROLLBACK;

SELECT student_number, first_name, middle_name,
       first_name = 'Вероника' AND middle_name = 'Игоревна' AS rollback_confirmed
FROM students
WHERE student_number = '0030';
