/*добавьте сюда запрос для решения задания 5*/
WITH menu_cte AS (
    SELECT 
        r.restaurant_name,
        'Пицца' AS dish_type,
        key AS pizza_name,
        value::INT AS price
    FROM cafe.restaurants r,
         json_each_text(r.menu)
    WHERE r.restaurant_type = 'pizzeria'
),
menu_with_rank AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY restaurant_name
               ORDER BY price DESC
           ) AS rn
    FROM menu_cte
)
SELECT restaurant_name, dish_type, pizza_name, price
FROM menu_with_rank
WHERE rn = 1;