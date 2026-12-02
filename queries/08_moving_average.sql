-- 8. Дневная выручка и скользящее среднее за 7 дней (рамка окна ROWS BETWEEN)
-- generate_series нужен, чтобы дни без заказов не пропадали
WITH days AS (
    SELECT d::date AS day FROM generate_series(DATE '2025-01-01', DATE '2025-12-31', INTERVAL '1 day') d
),
daily AS (
    SELECT o.order_date AS day, SUM(oi.qty * oi.price) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY o.order_date
)
SELECT d.day,
       COALESCE(dl.revenue, 0) AS revenue,
       ROUND(AVG(COALESCE(dl.revenue, 0)) OVER (ORDER BY d.day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 0) AS ma7
FROM days d
LEFT JOIN daily dl ON dl.day = d.day
ORDER BY d.day;
