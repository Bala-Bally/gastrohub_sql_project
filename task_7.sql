/*добавьте сюда запросы для решения задания 6*/
BEGIN;

LOCK TABLE cafe.managers IN SHARE MODE;

ALTER TABLE cafe.managers 
ADD COLUMN phones TEXT[];

WITH numbered AS (
    SELECT 
        manager_uuid,
        manager_name,
        manager_phone,
        ROW_NUMBER() OVER (ORDER BY manager_name) + 99 AS num
    FROM cafe.managers
),
new_phones AS (
    SELECT 
        manager_uuid,
        ARRAY[
            CONCAT('8-800-2500-', num),
            manager_phone
        ] AS phones
    FROM numbered
)
UPDATE cafe.managers m
SET phones = n.phones
FROM new_phones n
WHERE m.manager_uuid = n.manager_uuid;

ALTER TABLE cafe.managers 
DROP COLUMN manager_phone;

COMMIT;