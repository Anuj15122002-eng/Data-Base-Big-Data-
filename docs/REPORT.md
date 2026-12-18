# Food Delivery Database – Project Report

## 1. Introduction

For this project, I designed a MySQL database for a fictional food delivery service. It stores information about customers, restaurants, menu items, orders, payments and deliveries.

I wanted to model the main steps in a food delivery order. A customer places an order with a restaurant, chooses one or more menu items, makes a payment and waits for a delivery partner to bring the food.

## 2. Database structure

The database has 10 main tables. I kept the information in separate tables so that details do not have to be repeated every time a new order is placed.

| Table | What it stores |
| --- | --- |
| `customer` | Customer names and contact details. |
| `customer_address` | Delivery addresses saved by customers. |
| `restaurant` | Restaurant names, contact details and location. |
| `cuisine_category` | Categories used to organise menu items. |
| `menu_item` | The dishes offered by each restaurant and their prices. |
| `orders` | The main details of each order. |
| `order_item` | The dishes and quantities included in an order. |
| `payment` | Payment method, amount and payment status. |
| `delivery_partner` | Details of the people delivering orders. |
| `delivery` | The delivery assigned to an order and its current status. |

One important part of the design is the `order_item` table. An order can contain several dishes, and a dish can appear in many orders. Keeping these details in a separate table makes it easier to store quantities and calculate the cost of each order.

The relationships between the tables are shown in `ER_DIAGRAM.md`.

## 3. Keys and data rules

Each table has a primary key so that every record can be identified. Foreign keys connect records in related tables. For example, an order refers to a customer, a restaurant and a delivery address.

I also added constraints to help keep the data consistent. Customer email addresses and delivery partner phone numbers must be unique. Menu prices must be greater than zero, and order item quantities must be within the allowed range.

The database includes a trigger that checks whether a menu item belongs to the restaurant selected for the order. It also checks that the item is available. Other triggers update the order subtotal, example tax amount and total when an item is added or removed.

For the sample data, I used a 10% tax example and a delivery fee of £2.50. These values are assumptions for this project, not real-world tax guidance.

## 4. SQL features

The scripts demonstrate several MySQL features:

- Creating tables with primary keys, foreign keys and constraints.
- Adding and changing records.
- Selecting data from one or more tables.
- Using joins to bring related information together.
- Using `COUNT`, `SUM`, `GROUP BY` and `HAVING`.
- Writing subqueries and a common table expression (CTE).
- Using `DENSE_RANK` to rank restaurants by revenue.
- Creating views for order summaries and restaurant menus.
- Adding indexes for commonly used searches.
- Using triggers to check order items and update totals.
- Using transactions and `ROLLBACK` for examples that should not permanently change the sample data.

## 5. Example questions

The queries are based on questions that someone running a food delivery service might want to ask. For example:

- Which dishes are available at each restaurant?
- What items did a customer order?
- Which restaurant has the highest paid revenue?
- How many orders are placed, preparing or delivered?
- Which dishes are ordered most often?
- Which orders are above the average order value?
- How long did completed deliveries take?

These examples show how the database can be used to find information, not just store it.

## 6. Checking the database

I included a verification script to check the sample data after the setup scripts have been run. It checks order totals, whether order items belong to the correct restaurant, and whether paid amounts match the related order totals.

The SQL checks are included in the project, but their results should be confirmed by running the scripts on a MySQL 8.0.18 or newer server. I would only describe them as passed after checking the output on my own setup.

## 7. What I learned and what could be added

One thing I had to think about was how to represent an order with more than one dish. I used a separate `order_item` table because putting all the dishes into one field would make it harder to search, update quantities and calculate totals.

I also separated the delivery details from the order itself. This means an order can exist before a delivery partner has been assigned, and the delivery status can be updated separately.

If I worked on the project further, I would add a history of delivery status changes. At the moment, the database stores the current delivery status, but not every update that happened along the way. I would also look at making tax and delivery fees configurable instead of using the example values in the scripts.

## 8. Conclusion

This project gave me practice designing a relational database around a real-world type of process. It brings customers, restaurants, orders, payments and deliveries together, and the SQL files show different ways to query and manage the information.
