/*Добавьте в этот файл запросы, которые наполняют данными таблицы в схеме cafe данными*/
INSERT INTO cafe.restaurants (restaurant_name, restaurant_type, menu)
SELECT DISTINCT
    s.cafe_name,
    CASE 
        WHEN LOWER(s.type) = 'coffee_shop' THEN 'coffee_shop'
        WHEN LOWER(s.type) = 'restaurant' THEN 'restaurant'
        WHEN LOWER(s.type) = 'bar' THEN 'bar'
        WHEN LOWER(s.type) = 'pizzeria' THEN 'pizzeria'
    END::cafe.restaurant_type,
    m.menu
FROM raw_data.sales s
LEFT JOIN raw_data.menu m 
    ON s.cafe_name = m.cafe_name
WHERE NOT EXISTS (
    SELECT 1 FROM cafe.restaurants r
    WHERE r.restaurant_name = s.cafe_name
);

INSERT INTO cafe.managers (manager_name, manager_phone)
SELECT DISTINCT
    s.manager,
    s.manager_phone
FROM raw_data.sales s
WHERE NOT EXISTS (
    SELECT 1 FROM cafe.managers m
    WHERE m.manager_name = s.manager
      AND m.manager_phone = s.manager_phone
);

INSERT INTO cafe.restaurant_manager_work_dates (
    restaurant_uuid,
    manager_uuid,
    work_start_date,
    work_end_date
)
SELECT
    r.restaurant_uuid,
    m.manager_uuid,
    MIN(s.report_date),
    MAX(s.report_date)
FROM raw_data.sales s
JOIN cafe.restaurants r 
    ON s.cafe_name = r.restaurant_name
JOIN cafe.managers m 
    ON s.manager = m.manager_name
   AND s.manager_phone = m.manager_phone
GROUP BY r.restaurant_uuid, m.manager_uuid
ON CONFLICT DO NOTHING;

INSERT INTO cafe.sales (
    report_date,
    restaurant_uuid,
    avg_check
)
SELECT
    s.report_date,
    r.restaurant_uuid,
    s.avg_check
FROM raw_data.sales s
JOIN cafe.restaurants r 
    ON s.cafe_name = r.restaurant_name
ON CONFLICT DO NOTHING;