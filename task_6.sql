/*добавьте сюда запросы для решения задания 6*/
BEGIN;

SELECT r.restaurant_uuid
FROM cafe.restaurants r,
     jsonb_each_text(r.menu)
WHERE LOWER(key) LIKE '%капучино%'
FOR UPDATE;

WITH updated_menu AS (
    SELECT 
        restaurant_uuid,
        jsonb_object_agg(
            key,
            CASE 
                WHEN LOWER(key) LIKE '%капучино%' 
                THEN to_jsonb((value::numeric * 1.2))
                ELSE to_jsonb(value::numeric)
            END
        ) AS new_menu
    FROM cafe.restaurants r,
         jsonb_each_text(r.menu)
    GROUP BY restaurant_uuid
)
UPDATE cafe.restaurants r
SET menu = u.new_menu
FROM updated_menu u
WHERE r.restaurant_uuid = u.restaurant_uuid;

COMMIT;