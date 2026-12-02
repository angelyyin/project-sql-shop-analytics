-- 2. Топ-3 товара по выручке в каждой категории (ROW_NUMBER + PARTITION BY)
WITH product_revenue AS (
    SELECT p.category, p.name,
           SUM(oi.qty * oi.price) AS revenue
    FROM order_items oi
    JOIN orders   o ON o.order_id   = oi.order_id AND o.status = 'completed'
    JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.category, p.name
),
ranked AS (
    SELECT category, name, revenue,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY revenue DESC) AS rn
    FROM product_revenue
)
SELECT category, rn AS place, name, revenue
FROM ranked
WHERE rn <= 3
ORDER BY category, rn;
