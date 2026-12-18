USE food_delivery;

-- Run this separately to look at how MySQL plans the customer order lookup.

EXPLAIN
SELECT order_id, customer_id, order_datetime, order_status
FROM orders
WHERE customer_id = 1
ORDER BY order_datetime DESC;

-- The index is created in script 01, so it is already available here.
EXPLAIN ANALYZE
SELECT order_id, customer_id, order_datetime, order_status
FROM orders
WHERE customer_id = 1
ORDER BY order_datetime DESC;
