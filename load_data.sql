-- Загрузка CSV в таблицы. Запускать из папки проекта: psql -d shop -f load_data.sql
\copy customers   FROM 'data/customers.csv'   CSV HEADER
\copy products    FROM 'data/products.csv'    CSV HEADER
\copy orders      FROM 'data/orders.csv'      CSV HEADER
\copy order_items FROM 'data/order_items.csv' CSV HEADER
-- сдвигаем счётчики SERIAL после ручной вставки id
SELECT setval('customers_customer_id_seq', (SELECT MAX(customer_id) FROM customers));
SELECT setval('products_product_id_seq',   (SELECT MAX(product_id)  FROM products));
SELECT setval('orders_order_id_seq',       (SELECT MAX(order_id)    FROM orders));
