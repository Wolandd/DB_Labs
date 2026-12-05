-- ЛР №3, задание 2.3. Проверка WITH CHECK OPTION.

-- Запустить отдельно. Ожидается ошибка WITH CHECK OPTION для оценки 2.
UPDATE passed_results
SET grade = 2
WHERE student_id = 1 AND offering_id = 1;
