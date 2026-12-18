-- Food delivery database setup (MySQL 8.0.18+).
-- This resets the food_delivery database, so back up anything important first.

DROP DATABASE IF EXISTS food_delivery;
CREATE DATABASE food_delivery
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE food_delivery;

CREATE TABLE customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(25),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE customer_address (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    address_label VARCHAR(30) NOT NULL DEFAULT 'Home',
    street_address VARCHAR(150) NOT NULL,
    city VARCHAR(80) NOT NULL,
    postal_code VARCHAR(15) NOT NULL,
    delivery_instructions VARCHAR(255),
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_address_customer
      FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
      ON DELETE CASCADE
);

CREATE TABLE restaurant (
    restaurant_id INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_name VARCHAR(120) NOT NULL,
    phone VARCHAR(25),
    street_address VARCHAR(150) NOT NULL,
    city VARCHAR(80) NOT NULL,
    is_open BOOLEAN NOT NULL DEFAULT TRUE,
    average_prep_minutes SMALLINT NOT NULL DEFAULT 25,
    CONSTRAINT chk_restaurant_prep CHECK (average_prep_minutes BETWEEN 1 AND 180)
);

CREATE TABLE cuisine_category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE menu_item (
    menu_item_id INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_id INT NOT NULL,
    category_id INT NOT NULL,
    item_name VARCHAR(120) NOT NULL,
    description VARCHAR(255),
    price DECIMAL(8,2) NOT NULL,
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_menu_restaurant
      FOREIGN KEY (restaurant_id) REFERENCES restaurant(restaurant_id),
    CONSTRAINT fk_menu_category
      FOREIGN KEY (category_id) REFERENCES cuisine_category(category_id),
    CONSTRAINT chk_menu_price CHECK (price > 0),
    CONSTRAINT uq_restaurant_item UNIQUE (restaurant_id, item_name)
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    address_id INT NOT NULL,
    order_datetime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    order_status ENUM('Placed','Preparing','Ready','Out for delivery','Delivered','Cancelled')
      NOT NULL DEFAULT 'Placed',
    subtotal DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    delivery_fee DECIMAL(8,2) NOT NULL DEFAULT 2.50,
    tax_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    total_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    special_instructions VARCHAR(255),
    CONSTRAINT fk_order_customer
      FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
    CONSTRAINT fk_order_restaurant
      FOREIGN KEY (restaurant_id) REFERENCES restaurant(restaurant_id),
    CONSTRAINT fk_order_address
      FOREIGN KEY (address_id) REFERENCES customer_address(address_id),
    CONSTRAINT chk_order_amounts CHECK (
      subtotal >= 0 AND delivery_fee >= 0 AND tax_amount >= 0 AND total_amount >= 0
    )
);

CREATE TABLE order_item (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    menu_item_id INT NOT NULL,
    quantity SMALLINT NOT NULL,
    unit_price DECIMAL(8,2) NOT NULL,
    line_total DECIMAL(10,2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    CONSTRAINT fk_item_order
      FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_item_menu
      FOREIGN KEY (menu_item_id) REFERENCES menu_item(menu_item_id),
    CONSTRAINT chk_item_quantity CHECK (quantity BETWEEN 1 AND 50),
    CONSTRAINT chk_item_price CHECK (unit_price > 0)
);

CREATE TABLE payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    payment_datetime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_method ENUM('Card','Cash','PayPal','Online wallet') NOT NULL,
    payment_status ENUM('Pending','Paid','Failed','Refunded') NOT NULL DEFAULT 'Pending',
    amount DECIMAL(10,2) NOT NULL,
    transaction_reference VARCHAR(80) UNIQUE,
    CONSTRAINT fk_payment_order
      FOREIGN KEY (order_id) REFERENCES orders(order_id),
    CONSTRAINT chk_payment_amount CHECK (amount >= 0)
);

CREATE TABLE delivery_partner (
    partner_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone VARCHAR(25) NOT NULL UNIQUE,
    vehicle_type ENUM('Bicycle','Motorbike','Car','Scooter') NOT NULL,
    is_available BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE delivery (
    delivery_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL UNIQUE,
    partner_id INT,
    assigned_at DATETIME,
    picked_up_at DATETIME,
    delivered_at DATETIME,
    delivery_status ENUM('Waiting','Assigned','Picked up','Delivered','Failed')
      NOT NULL DEFAULT 'Waiting',
    CONSTRAINT fk_delivery_order
      FOREIGN KEY (order_id) REFERENCES orders(order_id),
    CONSTRAINT fk_delivery_partner
      FOREIGN KEY (partner_id) REFERENCES delivery_partner(partner_id),
    CONSTRAINT chk_delivery_times CHECK (
      (delivered_at IS NULL) OR
      (picked_up_at IS NOT NULL AND delivered_at >= picked_up_at)
    )
);

CREATE INDEX idx_address_customer ON customer_address(customer_id);
CREATE INDEX idx_menu_restaurant_category ON menu_item(restaurant_id, category_id);
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_datetime);
CREATE INDEX idx_orders_status_date ON orders(order_status, order_datetime);
CREATE INDEX idx_order_item_order ON order_item(order_id);
CREATE INDEX idx_delivery_partner_status ON delivery(partner_id, delivery_status);

CREATE VIEW v_order_summary AS
SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    r.restaurant_name,
    o.order_datetime,
    o.order_status,
    o.subtotal,
    o.delivery_fee,
    o.tax_amount,
    o.total_amount
FROM orders o
JOIN customer c ON c.customer_id = o.customer_id
JOIN restaurant r ON r.restaurant_id = o.restaurant_id;

CREATE VIEW v_restaurant_menu AS
SELECT
    r.restaurant_name,
    cc.category_name,
    mi.menu_item_id,
    mi.item_name,
    mi.description,
    mi.price,
    mi.is_available
FROM menu_item mi
JOIN restaurant r ON r.restaurant_id = mi.restaurant_id
JOIN cuisine_category cc ON cc.category_id = mi.category_id;

DELIMITER //

CREATE TRIGGER trg_order_item_before_insert
BEFORE INSERT ON order_item
FOR EACH ROW
BEGIN
    DECLARE v_order_restaurant INT;
    DECLARE v_item_restaurant INT;
    DECLARE v_available BOOLEAN;

    SELECT restaurant_id INTO v_order_restaurant
    FROM orders WHERE order_id = NEW.order_id;

    SELECT restaurant_id, is_available INTO v_item_restaurant, v_available
    FROM menu_item WHERE menu_item_id = NEW.menu_item_id;

    IF v_order_restaurant <> v_item_restaurant THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Menu item must belong to the restaurant on the order.';
    END IF;

    IF v_available = FALSE THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'This menu item is currently unavailable.';
    END IF;
END//

CREATE TRIGGER trg_order_item_after_insert
AFTER INSERT ON order_item
FOR EACH ROW
BEGIN
    UPDATE orders
    SET subtotal = (
        SELECT COALESCE(SUM(line_total), 0)
        FROM order_item WHERE order_id = NEW.order_id
    ),
    tax_amount = ROUND((
        SELECT COALESCE(SUM(line_total), 0)
        FROM order_item WHERE order_id = NEW.order_id
    ) * 0.10, 2),
    total_amount = ROUND((
        SELECT COALESCE(SUM(line_total), 0)
        FROM order_item WHERE order_id = NEW.order_id
    ) * 1.10 + delivery_fee, 2)
    WHERE order_id = NEW.order_id;
END//

CREATE TRIGGER trg_order_item_after_delete
AFTER DELETE ON order_item
FOR EACH ROW
BEGIN
    UPDATE orders
    SET subtotal = (
        SELECT COALESCE(SUM(line_total), 0)
        FROM order_item WHERE order_id = OLD.order_id
    ),
    tax_amount = ROUND((
        SELECT COALESCE(SUM(line_total), 0)
        FROM order_item WHERE order_id = OLD.order_id
    ) * 0.10, 2),
    total_amount = ROUND((
        SELECT COALESCE(SUM(line_total), 0)
        FROM order_item WHERE order_id = OLD.order_id
    ) * 1.10 + delivery_fee, 2)
    WHERE order_id = OLD.order_id;
END//

DELIMITER ;
