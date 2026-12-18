USE food_delivery;

-- A few checks to run after setting up the sample data.

SELECT COUNT(*) AS customer_count FROM customer;
SELECT COUNT(*) AS restaurant_count FROM restaurant;
SELECT COUNT(*) AS menu_item_count FROM menu_item;
SELECT COUNT(*) AS order_count FROM orders;

-- No rows should be returned if all order totals are consistent.
SELECT order_id, subtotal, tax_amount, delivery_fee, total_amount,
       ROUND(subtotal + tax_amount + delivery_fee, 2) AS expected_total
FROM orders
WHERE total_amount <> ROUND(subtotal + tax_amount + delivery_fee, 2);

-- Compare revenue totals calculated from the payment table and order table.
SELECT
    (SELECT COALESCE(SUM(amount), 0) FROM payment WHERE payment_status = 'Paid') AS paid_payment_total,
    (SELECT COALESCE(SUM(o.total_amount), 0)
       FROM orders o JOIN payment p ON p.order_id = o.order_id
      WHERE p.payment_status = 'Paid') AS paid_order_total;

-- Delivery records and their current status.
SELECT o.order_id, o.order_status, d.delivery_status,
       CONCAT(dp.first_name, ' ', dp.last_name) AS delivery_partner
FROM orders o
LEFT JOIN delivery d ON d.order_id = o.order_id
LEFT JOIN delivery_partner dp ON dp.partner_id = d.partner_id
ORDER BY o.order_id;
