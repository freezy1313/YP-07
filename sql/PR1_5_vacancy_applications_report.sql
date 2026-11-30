-- ПР1.5. Создание запроса
-- Сводка по вакансиям агентства: должность, агент, оклад, статус,
-- количество откликов, приглашений и отказов, дата последнего отклика.
-- СУБД: PostgreSQL 18, база данных ais_agency_employment.
-- Запуск:
--   psql -U postgres -h localhost -p 5432 -d ais_agency_employment \
--        -f sql/PR1_5_vacancy_applications_report.sql

WITH application_stats AS (
    SELECT
        a.vacancy_id,
        COUNT(*) AS applications_count,
        COUNT(*) FILTER (
            WHERE s.name = 'Приглашение на собеседование'
        ) AS invited_count,
        COUNT(*) FILTER (
            WHERE s.name = 'Отказ'
        ) AS rejected_count,
        MAX(a.response_date) AS last_response_date
    FROM applications a
    JOIN application_statuses s
        ON s.application_status_id = a.application_status_id
    GROUP BY a.vacancy_id
)
SELECT
    v.vacancy_id AS "ID",
    pt.name AS "Должность",
    u.last_name || ' ' || LEFT(u.first_name, 1) || '.' ||
        LEFT(u.middle_name, 1) || '.' AS "Агент",
    v.salary AS "Оклад",
    CASE
        WHEN v.closed_at IS NULL THEN 'Открыта'
        ELSE 'Закрыта'
    END AS "Статус",
    COALESCE(st.applications_count, 0) AS "Отклики",
    COALESCE(st.invited_count, 0) AS "Приглашены",
    COALESCE(st.rejected_count, 0) AS "Отказы",
    COALESCE(TO_CHAR(st.last_response_date, 'DD.MM.YYYY'), '—') AS "Последний отклик"
FROM vacancies v
JOIN users u
    ON u.user_id = v.user_id
JOIN position_titles pt
    ON pt.position_title_id = v.position_title_id
JOIN employment_types et
    ON et.employment_type_id = v.employment_type_id
JOIN work_modes wm
    ON wm.work_mode_id = v.work_mode_id
LEFT JOIN application_stats st
    ON st.vacancy_id = v.vacancy_id
ORDER BY v.vacancy_id;
