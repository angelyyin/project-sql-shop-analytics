-- 10. Что покупают вместе: пары товаров в одном заказе (самосоединение order_items)
-- a.product_id < b.product_id, чтобы каждая пара считалась один раз
SELECT p1.name AS product_a,
       p2.name AS product_b,
       COUNT(*) AS together_cnt
FROM order_items a
JOIN order_items b ON b.order_id = a.order_id AND a.product_id < b.product_id
JOIN products p1   ON p1.product_id = a.product_id
JOIN products p2   ON p2.product_id = b.product_id
GROUP BY p1.name, p2.name
ORDER BY together_cnt DESC, product_a
LIMIT 10;
