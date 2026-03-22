/*добавьте сюда запрос для решения задания 1*/
CREATE OR REPLACE VIEW cafe.top3_avg_check AS
WITH avg_sales AS (
    SELECT 
        restaurant_uuid,
        ROUND(AVG(avg_check), 2) AS avg_check
    FROM cafe.sales
    GROUP BY restaurant_uuid
),
ranked AS (
    SELECT 
        r.restaurant_name,
        r.restaurant_type,
        a.avg_check,
        ROW_NUMBER() OVER (
            PARTITION BY r.restaurant_type
            ORDER BY a.avg_check DESC
        ) AS rn
    FROM avg_sales a
    JOIN cafe.restaurants r 
        ON a.restaurant_uuid = r.restaurant_uuid
)
SELECT restaurant_name, restaurant_type, avg_check
FROM ranked
WHERE rn <= 3;