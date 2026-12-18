USE food_delivery;

-- Customers and their saved delivery addresses.
SELECT c.customer_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       a.address_label, a.street_address, a.city, a.postal_code
FROM customer c
LEFT JOIN customer_address a ON a.customer_id = c.customer_id
ORDER BY c.customer_id;

-- Available dishes, grouped by restaurant.
SELECT restaurant_name, category_name, item_name, price
FROM v_restaurant_menu
WHERE is_available = TRUE
ORDER BY restaurant_name, category_name, item_name;

-- Order list with the customer and restaurant names.
SELECT * FROM v_order_summary
ORDER BY order_datetime DESC;

-- Which dishes are included in each order?
SELECT oi.order_id, mi.item_name, oi.quantity, oi.unit_price, oi.line_total
FROM order_item oi
JOIN menu_item mi ON mi.menu_item_id = oi.menu_item_id
ORDER BY oi.order_id, oi.order_item_id;

-- Revenue by restaurant. Only count payments marked as paid.
SELECT r.restaurant_name, SUM(p.amount) AS paid_revenue
FROM payment p
JOIN orders o ON o.order_id = p.order_id
JOIN restaurant r ON r.restaurant_id = o.restaurant_id
WHERE p.payment_status = 'Paid'
GROUP BY r.restaurant_id, r.restaurant_name
ORDER BY paid_revenue DESC;

-- How many orders are at each stage?
SELECT order_status, COUNT(*) AS order_count
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;

-- Most ordered dishes (cancelled orders are left out).
SELECT mi.item_name, SUM(oi.quantity) AS quantity_ordered
FROM order_item oi
JOIN menu_item mi ON mi.menu_item_id = oi.menu_item_id
JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY mi.menu_item_id, mi.item_name
ORDER BY quantity_ordered DESC, mi.item_name
LIMIT 5;

-- Customers who have ordered more than once.
SELECT c.customer_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       COUNT(o.order_id) AS number_of_orders
FROM customer c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(o.order_id) > 1;

-- Find orders that are above the overall average.
SELECT order_id, total_amount
FROM orders
WHERE total_amount > (SELECT AVG(total_amount) FROM orders)
ORDER BY total_amount DESC;

-- Restaurants earning more than the average across all restaurants.
WITH restaurant_revenue AS (
    SELECT r.restaurant_id, r.restaurant_name,
           COALESCE(SUM(CASE WHEN p.payment_status = 'Paid' THEN p.amount ELSE 0 END), 0) AS revenue
    FROM restaurant r
    LEFT JOIN orders o ON o.restaurant_id = r.restaurant_id
    LEFT JOIN payment p ON p.order_id = o.order_id
    GROUP BY r.restaurant_id, r.restaurant_name
)
SELECT restaurant_name, revenue
FROM restaurant_revenue
WHERE revenue > (SELECT AVG(revenue) FROM restaurant_revenue);

-- Rank restaurants using their paid revenue.
WITH restaurant_revenue AS (
    SELECT r.restaurant_id, r.restaurant_name,
           COALESCE(SUM(CASE WHEN p.payment_status = 'Paid' THEN p.amount ELSE 0 END), 0) AS revenue
    FROM restaurant r
    LEFT JOIN orders o ON o.restaurant_id = r.restaurant_id
    LEFT JOIN payment p ON p.order_id = o.order_id
    GROUP BY r.restaurant_id, r.restaurant_name
)
SELECT restaurant_name, revenue,
       DENSE_RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM restaurant_revenue;

-- How many minutes passed between pickup and delivery?
SELECT d.delivery_id, d.order_id,
       CONCAT(dp.first_name, ' ', dp.last_name) AS delivery_partner,
       TIMESTAMPDIFF(MINUTE, d.picked_up_at, d.delivered_at) AS delivery_minutes
FROM delivery d
JOIN delivery_partner dp ON dp.partner_id = d.partner_id
WHERE d.picked_up_at IS NOT NULL AND d.delivered_at IS NOT NULL;
