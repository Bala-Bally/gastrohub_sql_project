/*добавьте сюда запрос для решения задания 3*/
SELECT 
    r.restaurant_name,
    COUNT(*) - 1 AS manager_changes
FROM cafe.restaurant_manager_work_dates rm
JOIN cafe.restaurants r 
    ON rm.restaurant_uuid = r.restaurant_uuid
GROUP BY r.restaurant_name
ORDER BY manager_changes DESC
LIMIT 3;