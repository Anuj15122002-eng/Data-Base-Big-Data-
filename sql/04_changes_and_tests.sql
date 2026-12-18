USE food_delivery;

-- A small insert/update example. Roll it back afterwards to keep the sample data unchanged.
START TRANSACTION;

INSERT INTO customer (first_name, last_name, email, phone)
VALUES ('Test', 'Customer', 'test.customer@example.com', '07000 000000');

SET @new_customer_id = LAST_INSERT_ID();

INSERT INTO customer_address
(customer_id, address_label, street_address, city, postal_code, is_default)
VALUES (@new_customer_id, 'Home', '1 Test Street', 'Leeds', 'LS1 1AA', TRUE);

UPDATE customer
SET phone = '07000 000001'
WHERE customer_id = @new_customer_id;

SELECT * FROM customer WHERE customer_id = @new_customer_id;

ROLLBACK;

-- Try changing a menu price, then roll back the change.
START TRANSACTION;
UPDATE menu_item SET price = price + 1.00 WHERE menu_item_id = 1;
SELECT menu_item_id, item_name, price FROM menu_item WHERE menu_item_id = 1;
ROLLBACK;

-- Checks that should return no rows.
-- A. Order totals should equal subtotal + tax + delivery fee.
SELECT order_id, total_amount,
       ROUND(subtotal + tax_amount + delivery_fee, 2) AS calculated_total
FROM orders
WHERE total_amount <> ROUND(subtotal + tax_amount + delivery_fee, 2);

-- B. Every order item should belong to the same restaurant as its order.
SELECT oi.order_item_id
FROM order_item oi
JOIN orders o ON o.order_id = oi.order_id
JOIN menu_item mi ON mi.menu_item_id = oi.menu_item_id
WHERE o.restaurant_id <> mi.restaurant_id;

-- C. A delivered order should have a delivery record marked Delivered.
SELECT o.order_id
FROM orders o
LEFT JOIN delivery d ON d.order_id = o.order_id
WHERE o.order_status = 'Delivered'
  AND (d.delivery_id IS NULL OR d.delivery_status <> 'Delivered');

-- D. Payment amount should match order total for paid payments.
SELECT p.payment_id, p.amount, o.total_amount
FROM payment p
JOIN orders o ON o.order_id = p.order_id
WHERE p.payment_status = 'Paid'
  AND p.amount <> o.total_amount;
