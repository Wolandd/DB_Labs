-- ЛР №2, задание 1.1. Тестовые данные.

-- Дополнительные студенты и преподаватели вымышлены.
BEGIN;

INSERT INTO student_groups (group_code)
VALUES
    ('study_group_04'),
    ('study_group_05');

INSERT INTO teachers (last_name, first_name, middle_name)
VALUES
    ('Соколов', 'Алексей', 'Петрович'),
    ('Орлова', 'Елена', 'Сергеевна'),
    ('Васильева', 'Анна', NULL);

INSERT INTO courses (course_code, course_name)
VALUES
    ('prog', 'Основы программирования'),
    ('alg', 'Алгоритмы и структуры данных'),
    ('net', 'Компьютерные сети'),
    ('os', 'Операционные системы'),
    ('stats', 'Теория вероятностей и математическая статистика');

INSERT INTO students (student_number, last_name, first_name, middle_name, group_id)
SELECT v.student_number, v.last_name, v.first_name, v.middle_name, g.group_id
FROM (VALUES
    ('0011', 'Петров', 'Дмитрий', 'Алексеевич', 'study_group_01'),
    ('0012', 'Соколова', 'Анна', 'Дмитриевна', 'study_group_01'),
    ('0013', 'Кузнецов', 'Павел', 'Сергеевич', 'study_group_01'),
    ('0014', 'Попова', 'Екатерина', 'Андреевна', 'study_group_01'),
    ('0015', 'Волков', 'Никита', NULL, 'study_group_01'),
    ('0016', 'Морозова', 'Дарья', 'Олеговна', 'study_group_02'),
    ('0017', 'Новиков', 'Илья', 'Викторович', 'study_group_02'),
    ('0018', 'Федорова', 'Мария', 'Александровна', 'study_group_02'),
    ('0019', 'Михайлов', 'Егор', 'Денисович', 'study_group_02'),
    ('0020', 'Павлова', 'Полина', 'Романовна', 'study_group_02'),
    ('0021', 'Алексеев', 'Максим', 'Игоревич', 'study_group_03'),
    ('0022', 'Семенова', 'Алиса', 'Павловна', 'study_group_03'),
    ('0023', 'Егоров', 'Артем', 'Андреевич', 'study_group_03'),
    ('0024', 'Козлова', 'Софья', NULL, 'study_group_03'),
    ('0025', 'Степанов', 'Кирилл', 'Михайлович', 'study_group_03'),
    ('0026', 'Николаева', 'Виктория', 'Олеговна', 'study_group_04'),
    ('0027', 'Орлов', 'Даниил', 'Алексеевич', 'study_group_04'),
    ('0028', 'Захарова', 'Анастасия', 'Сергеевна', 'study_group_04'),
    ('0029', 'Андреев', 'Роман', NULL, 'study_group_04'),
    ('0030', 'Климова', 'Вероника', 'Игоревна', 'study_group_04')
) AS v(student_number, last_name, first_name, middle_name, group_code)
JOIN student_groups AS g ON g.group_code = v.group_code;

-- Новые проведения начинаются в сентябре, октябре и ноябре 2026 года.
INSERT INTO course_offerings (course_id, teacher_id, start_date, end_date, total_hours)
SELECT c.course_id, t.teacher_id, v.start_date, v.end_date, v.total_hours
FROM (VALUES
    ('prog', NULL, 'Соколов', 'Алексей', DATE '2026-09-01', DATE '2026-09-30', 72),
    ('alg', NULL, 'Соколов', 'Алексей', DATE '2026-09-01', DATE '2026-09-30', 72),
    ('net', NULL, 'Орлова', 'Елена', DATE '2026-10-01', DATE '2026-10-31', 72),
    ('os', NULL, 'Орлова', 'Елена', DATE '2026-10-01', DATE '2026-10-31', 108),
    ('db', 1, NULL, NULL, DATE '2026-10-01', DATE '2026-10-31', 72),
    ('ml', 2, NULL, NULL, DATE '2026-10-01', DATE '2026-10-31', 108),
    ('prog', NULL, 'Соколов', 'Алексей', DATE '2026-11-01', DATE '2026-11-30', 72),
    ('math', 3, NULL, NULL, DATE '2026-11-01', DATE '2026-11-30', 72)
) AS v(course_code, teacher_id, teacher_last_name, teacher_first_name, start_date, end_date, total_hours)
JOIN courses AS c ON c.course_code = v.course_code
JOIN teachers AS t ON t.teacher_id = v.teacher_id
    OR (t.last_name = v.teacher_last_name AND t.first_name = v.teacher_first_name);

-- NULL — оценка не выставлена; 2 — неудовлетворительно; 3–5 — сдано.
INSERT INTO student_results (student_id, offering_id, grade)
SELECT s.student_id, co.offering_id, v.grade
FROM (VALUES
    ('0011', 'prog', DATE '2026-09-01', 5),
    ('0012', 'prog', DATE '2026-09-01', 4),
    ('0013', 'prog', DATE '2026-09-01', 3),
    ('0014', 'prog', DATE '2026-09-01', 2),
    ('0015', 'prog', DATE '2026-09-01', 5),
    ('0016', 'prog', DATE '2026-09-01', 4),
    ('0017', 'prog', DATE '2026-09-01', 3),
    ('0018', 'prog', DATE '2026-09-01', 2),
    ('0019', 'prog', DATE '2026-09-01', 5),
    ('0020', 'prog', DATE '2026-09-01', 4),
    ('0021', 'prog', DATE '2026-09-01', 3),
    ('0022', 'prog', DATE '2026-09-01', 2),
    ('0011', 'alg', DATE '2026-09-01', 4),
    ('0012', 'alg', DATE '2026-09-01', 5),
    ('0013', 'alg', DATE '2026-09-01', 3),
    ('0014', 'alg', DATE '2026-09-01', 2),
    ('0015', 'alg', DATE '2026-09-01', 4),
    ('0016', 'alg', DATE '2026-09-01', 5),
    ('0017', 'alg', DATE '2026-09-01', 3),
    ('0018', 'alg', DATE '2026-09-01', 2),
    ('0019', 'alg', DATE '2026-09-01', 4),
    ('0020', 'alg', DATE '2026-09-01', 5),
    ('0021', 'alg', DATE '2026-09-01', 3),
    ('0022', 'alg', DATE '2026-09-01', 2),
    ('0019', 'net', DATE '2026-10-01', 5),
    ('0020', 'net', DATE '2026-10-01', 4),
    ('0021', 'net', DATE '2026-10-01', 3),
    ('0022', 'net', DATE '2026-10-01', 2),
    ('0023', 'net', DATE '2026-10-01', 5),
    ('0024', 'net', DATE '2026-10-01', 4),
    ('0025', 'net', DATE '2026-10-01', 3),
    ('0026', 'net', DATE '2026-10-01', 5),
    ('0027', 'net', DATE '2026-10-01', 4),
    ('0028', 'net', DATE '2026-10-01', 2),
    ('0021', 'os', DATE '2026-10-01', 4),
    ('0022', 'os', DATE '2026-10-01', 5),
    ('0023', 'os', DATE '2026-10-01', 3),
    ('0024', 'os', DATE '2026-10-01', 2),
    ('0025', 'os', DATE '2026-10-01', 4),
    ('0026', 'os', DATE '2026-10-01', 5),
    ('0027', 'os', DATE '2026-10-01', 3),
    ('0028', 'os', DATE '2026-10-01', 2),
    ('0001', 'db', DATE '2026-10-01', 5),
    ('0002', 'db', DATE '2026-10-01', 4),
    ('0003', 'db', DATE '2026-10-01', 3),
    ('0004', 'db', DATE '2026-10-01', 2),
    ('0011', 'db', DATE '2026-10-01', 5),
    ('0012', 'db', DATE '2026-10-01', 4),
    ('0026', 'db', DATE '2026-10-01', 3),
    ('0027', 'db', DATE '2026-10-01', 5),
    ('0005', 'ml', DATE '2026-10-01', 4),
    ('0006', 'ml', DATE '2026-10-01', 5),
    ('0007', 'ml', DATE '2026-10-01', 3),
    ('0008', 'ml', DATE '2026-10-01', 2),
    ('0023', 'ml', DATE '2026-10-01', 4),
    ('0024', 'ml', DATE '2026-10-01', 5),
    ('0011', 'prog', DATE '2026-11-01', NULL),
    ('0012', 'prog', DATE '2026-11-01', NULL),
    ('0013', 'prog', DATE '2026-11-01', NULL),
    ('0014', 'prog', DATE '2026-11-01', NULL),
    ('0025', 'prog', DATE '2026-11-01', NULL),
    ('0026', 'prog', DATE '2026-11-01', NULL),
    ('0027', 'prog', DATE '2026-11-01', NULL),
    ('0028', 'prog', DATE '2026-11-01', NULL)
) AS v(student_number, course_code, start_date, grade)
JOIN students AS s ON s.student_number = v.student_number
JOIN courses AS c ON c.course_code = v.course_code
JOIN course_offerings AS co ON co.course_id = c.course_id
    AND co.start_date = v.start_date;

COMMIT;
