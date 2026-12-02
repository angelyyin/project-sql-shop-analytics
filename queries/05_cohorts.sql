-- 5. Когортный анализ: когорта = месяц регистрации клиента.
-- Показываем, какая доля клиентов когорты сделала заказ в 0-й, 1-й, 2-й... месяц после регистрации.
WITH cohort AS (
    SELECT customer_id, date_trunc('month', reg_date)::date AS cohort_month
    FROM customers
),
activity AS (
    SELECT DISTINCT o.customer_id,
           (EXTRACT(YEAR FROM age(date_trunc('month', o.order_date), c.cohort_month)) * 12
          + EXTRACT(MONTH FROM age(date_trunc('month', o.order_date), c.cohort_month)))::int AS month_n
    FROM orders o
    JOIN cohort c ON c.customer_id = o.customer_id
    WHERE o.status = 'completed'
),
cohort_size AS (
    SELECT cohort_month, COUNT(*) AS size FROM cohort GROUP BY cohort_month
)
SELECT cs.cohort_month, cs.size, a.month_n,
       COUNT(DISTINCT a.customer_id) AS active,
       ROUND(100.0 * COUNT(DISTINCT a.customer_id) / cs.size, 1) AS retention_pct
FROM activity a
JOIN cohort c       ON c.customer_id = a.customer_id
JOIN cohort_size cs ON cs.cohort_month = c.cohort_month
WHERE a.month_n BETWEEN 0 AND 3
GROUP BY cs.cohort_month, cs.size, a.month_n
ORDER BY cs.cohort_month, a.month_n;
