-- 6. RFM-сегментация клиентов (NTILE): давность, частота, сумма покупок.
-- Дата "сегодня" фиксирована, чтобы результат не менялся.
WITH base AS (
    SELECT o.customer_id,
           DATE '2025-12-31' - MAX(o.order_date) AS recency_days,
           COUNT(DISTINCT o.order_id)            AS frequency,
           SUM(oi.qty * oi.price)                AS monetary
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'completed'
    GROUP BY o.customer_id
),
scored AS (
    SELECT *,
           NTILE(4) OVER (ORDER BY recency_days DESC) AS r,   -- 4 = купил недавно
           NTILE(4) OVER (ORDER BY frequency)         AS f,
           NTILE(4) OVER (ORDER BY monetary)          AS m
    FROM base
),
segments AS (
    SELECT *,
           CASE WHEN r >= 3 AND f >= 3 AND m >= 3 THEN 'Лучшие'
                WHEN r >= 3 AND f <= 2             THEN 'Новые / редкие'
                WHEN r <= 2 AND f >= 3             THEN 'Уходящие (были активны)'
                ELSE 'Остальные' END AS segment
    FROM scored
)
SELECT segment,
       COUNT(*)                  AS customers,
       ROUND(AVG(monetary), 0)   AS avg_spent,
       ROUND(AVG(frequency), 1)  AS avg_orders
FROM segments
GROUP BY segment
ORDER BY avg_spent DESC;
