/*добавьте сюда запрос для решения задания 2*/
DROP MATERIALIZED VIEW IF EXISTS cafe.mv_avg_check_by_year;

CREATE MATERIALIZED VIEW cafe.mv_avg_check_by_year AS
WITH yearly_avg AS (
    SELECT 
        restaurant_uuid,
        EXTRACT(YEAR FROM report_date) AS year,
        ROUND(AVG(avg_check), 2) AS avg_check
    FROM cafe.sales
    WHERE EXTRACT(YEAR FROM report_date) <> 2023
    GROUP BY restaurant_uuid, year
),
with_names AS (
    SELECT 
        y.year,
        r.restaurant_name,
        r.restaurant_type,
        y.avg_check,
        LAG(y.avg_check) OVER (
            PARTITION BY r.restaurant_name
            ORDER BY y.year
        ) AS prev_year_avg
    FROM yearly_avg y
    JOIN cafe.restaurants r 
        ON y.restaurant_uuid = r.restaurant_uuid
)
SELECT 
    year,
    restaurant_name,
    restaurant_type,
    avg_check AS current_year_avg,
    prev_year_avg,
    CASE 
        WHEN prev_year_avg IS NULL THEN NULL
        ELSE ROUND((avg_check - prev_year_avg) / prev_year_avg * 100, 2)
    END AS pct_change
FROM with_names;