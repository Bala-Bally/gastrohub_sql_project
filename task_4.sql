/*добавьте сюда запрос для решения задания 4*/
WITH pizzas AS (
    SELECT 
        r.restaurant_name,
        COUNT(*) AS pizza_count
    FROM cafe.restaurants r,
         json_each_text(r.menu)
    WHERE r.restaurant_type = 'pizzeria'
    GROUP BY r.restaurant_name
),
ranked AS (
    SELECT *,
           DENSE_RANK() OVER (ORDER BY pizza_count DESC) AS rnk
    FROM pizzas
)
SELECT restaurant_name, pizza_count
FROM ranked
WHERE rnk = 1;