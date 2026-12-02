-- 3. ABC-анализ товаров: A - товары, которые дают первые 80% выручки,
-- B - следующие 15%, C - последние 5% (накопленная сумма через SUM OVER)
WITH product_revenue AS (
    SELECT p.name, SUM(oi.qty * oi.price) AS revenue
    FROM order_items oi
    JOIN orders   o ON o.order_id   = oi.order_id AND o.status = 'completed'
    JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.name
),
shares AS (
    SELECT name, revenue,
           SUM(revenue) OVER (ORDER BY revenue DESC, name)
               / SUM(revenue) OVER () AS cum_share
    FROM product_revenue
)
SELECT name, revenue,
       ROUND(100 * cum_share, 1) AS cum_share_pct,
       CASE WHEN cum_share <= 0.80 THEN 'A'
            WHEN cum_share <= 0.95 THEN 'B'
            ELSE 'C' END AS abc_class
FROM shares
ORDER BY revenue DESC;
