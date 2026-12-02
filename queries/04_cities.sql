-- 4. Города: число заказов, выручка и средний чек (только города, где больше 100 заказов)
WITH order_totals AS (
    SELECT o.order_id, o.customer_id, SUM(oi.qty * oi.price) AS total
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY o.order_id, o.customer_id
)
SELECT c.city,
       COUNT(*)                 AS orders_cnt,
       ROUND(SUM(t.total), 0)   AS revenue,
       ROUND(AVG(t.total), 0)   AS avg_check
FROM order_totals t
JOIN customers c ON c.customer_id = t.customer_id
GROUP BY c.city
HAVING COUNT(*) > 100
ORDER BY revenue DESC;
