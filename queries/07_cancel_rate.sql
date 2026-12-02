-- 7. Доля отмен по категориям товаров (FILTER)
SELECT p.category,
       COUNT(DISTINCT o.order_id)                                         AS orders_cnt,
       COUNT(DISTINCT o.order_id) FILTER (WHERE o.status = 'cancelled')   AS cancelled,
       ROUND(100.0 * COUNT(DISTINCT o.order_id) FILTER (WHERE o.status = 'cancelled')
             / COUNT(DISTINCT o.order_id), 1)                             AS cancel_pct
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY cancel_pct DESC;
