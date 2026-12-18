USE food_delivery;

INSERT INTO customer (customer_id, first_name, last_name, email, phone) VALUES
(1,'Amelia','Brown','amelia.brown@example.com','07111 100001'),
(2,'Noah','Wilson','noah.wilson@example.com','07111 100002'),
(3,'Olivia','Taylor','olivia.taylor@example.com','07111 100003'),
(4,'Liam','Davies','liam.davies@example.com','07111 100004'),
(5,'Mia','Evans','mia.evans@example.com','07111 100005');

INSERT INTO customer_address
(address_id, customer_id, address_label, street_address, city, postal_code, delivery_instructions, is_default) VALUES
(1,1,'Home','14 Oak Street','Leeds','LS1 2AB','Leave at the front door.',TRUE),
(2,2,'Flat','8 Park Road, Flat 3','Leeds','LS2 8CD','Please ring apartment 3.',TRUE),
(3,3,'Home','22 River Lane','Leeds','LS6 1EF',NULL,TRUE),
(4,4,'Work','5 Market Street','Leeds','LS1 4GH','Reception desk.',TRUE),
(5,5,'Home','31 Green Avenue','Leeds','LS7 2JK','Call on arrival.',TRUE);

INSERT INTO restaurant
(restaurant_id, restaurant_name, phone, street_address, city, is_open, average_prep_minutes) VALUES
(1,'Spice Route','0113 555 0101','10 City Square','Leeds',TRUE,30),
(2,'Green Bowl Kitchen','0113 555 0102','24 North Street','Leeds',TRUE,20),
(3,'The Pizza Corner','0113 555 0103','7 Station Road','Leeds',TRUE,25);

INSERT INTO cuisine_category (category_id, category_name) VALUES
(1,'Starters'),(2,'Main Courses'),(3,'Sides'),(4,'Desserts'),(5,'Drinks');

INSERT INTO menu_item
(menu_item_id, restaurant_id, category_id, item_name, description, price, is_available) VALUES
(1,1,1,'Vegetable Samosa','Two crisp pastries with vegetable filling.',4.50,TRUE),
(2,1,2,'Butter Chicken','Chicken in a mild tomato and butter sauce.',12.95,TRUE),
(3,1,2,'Chana Masala','Chickpeas cooked with spices.',9.95,TRUE),
(4,1,3,'Garlic Naan','Freshly baked garlic flatbread.',3.50,TRUE),
(5,1,5,'Mango Lassi','Yoghurt drink with mango.',3.95,TRUE),
(6,2,2,'Falafel Bowl','Falafel with rice and salad.',10.50,TRUE),
(7,2,2,'Halloumi Salad','Grilled halloumi with mixed leaves.',11.25,TRUE),
(8,2,3,'Sweet Potato Fries','Oven-baked sweet potato fries.',4.25,TRUE),
(9,2,5,'Fresh Lemonade','House-made lemonade.',2.95,TRUE),
(10,3,2,'Margherita Pizza','Tomato, mozzarella and basil.',10.00,TRUE),
(11,3,2,'Pepperoni Pizza','Pepperoni with mozzarella.',12.50,TRUE),
(12,3,4,'Chocolate Brownie','Chocolate brownie served as a dessert.',4.75,TRUE);

INSERT INTO delivery_partner
(partner_id, first_name, last_name, phone, vehicle_type, is_available) VALUES
(1,'Jack','Miller','07222 200001','Bicycle',TRUE),
(2,'Sofia','Clark','07222 200002','Scooter',FALSE),
(3,'Ethan','Hall','07222 200003','Motorbike',TRUE),
(4,'Isla','White','07222 200004','Bicycle',TRUE);

INSERT INTO orders
(order_id, customer_id, restaurant_id, address_id, order_datetime, order_status, delivery_fee, special_instructions) VALUES
(1,1,1,1,'2026-12-10 18:15:00','Delivered',2.50,'No onions, please.'),
(2,2,3,2,'2026-12-10 19:05:00','Delivered',2.50,NULL),
(3,3,2,3,'2026-12-11 12:20:00','Out for delivery',2.50,'Use the side entrance.'),
(4,4,1,4,'2026-12-11 18:40:00','Preparing',2.50,NULL),
(5,5,3,5,'2026-12-12 20:10:00','Cancelled',2.50,NULL),
(6,1,2,1,'2026-12-13 13:00:00','Placed',2.50,'Extra napkins.');

INSERT INTO order_item (order_id, menu_item_id, quantity, unit_price) VALUES
(1,2,1,12.95),(1,4,2,3.50),(1,5,1,3.95),
(2,10,1,10.00),(2,11,1,12.50),
(3,6,1,10.50),(3,8,1,4.25),(3,9,2,2.95),
(4,1,2,4.50),(4,3,1,9.95),
(5,11,1,12.50),
(6,7,1,11.25),(6,8,1,4.25);

INSERT INTO payment
(payment_id, order_id, payment_datetime, payment_method, payment_status, amount, transaction_reference) VALUES
(1,1,'2026-12-10 18:45:00','Card','Paid',28.79,'FD-PAY-1001'),
(2,2,'2026-12-10 19:35:00','PayPal','Paid',27.25,'FD-PAY-1002'),
(3,3,'2026-12-11 12:25:00','Card','Paid',25.22,'FD-PAY-1003'),
(4,4,'2026-12-11 18:42:00','Cash','Pending',0.00,NULL),
(5,5,'2026-12-12 20:12:00','Card','Refunded',16.25,'FD-PAY-1005');

INSERT INTO delivery
(delivery_id, order_id, partner_id, assigned_at, picked_up_at, delivered_at, delivery_status) VALUES
(1,1,1,'2026-12-10 18:25:00','2026-12-10 18:40:00','2026-12-10 18:55:00','Delivered'),
(2,2,3,'2026-12-10 19:15:00','2026-12-10 19:30:00','2026-12-10 19:50:00','Delivered'),
(3,3,2,'2026-12-11 12:35:00','2026-12-11 12:55:00',NULL,'Picked up'),
(4,4,NULL,NULL,NULL,NULL,'Waiting'),
(5,5,NULL,NULL,NULL,NULL,'Failed');
