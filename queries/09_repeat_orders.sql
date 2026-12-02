-- 9. Сколько клиентов сделали повторный заказ в течение 30 дней после предыдущего (LAG)
WITH ordered AS (
    SELECT customer_id, order_date,
           LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS prev_date
    FROM orders
    WHERE status = 'completed'
)
SELECT COUNT(DISTINCT customer_id) FILTER (WHERE order_date - prev_date <= 30) AS repeat_30d_customers,
       COUNT(DISTINCT customer_id) FILTER (WHERE prev_date IS NOT NULL)        AS customers_with_2plus_orders,
       COUNT(DISTINCT customer_id)                                             AS all_customers,
       ROUND(100.0 * COUNT(DISTINCT customer_id) FILTER (WHERE order_date - prev_date <= 30)
             / COUNT(DISTINCT customer_id), 1)                                 AS repeat_30d_pct
FROM ordered;
