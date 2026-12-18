# Food Delivery Database

## About the project

For this project, I designed a MySQL database for a fictional food delivery service. The idea is to keep the main information about an order in one place, from the customer choosing food to the order being delivered.

The database stores details about customers, restaurants, menu items, orders, payments and delivery partners. I chose this topic because these parts are connected, which makes it a good example for practising relational database design.

## What is included?

The database is split into 10 tables:

- `customer` and `customer_address` hold customer details and the addresses they use for deliveries.
- `restaurant`, `cuisine_category` and `menu_item` store restaurant and menu information.
- `orders` and `order_item` keep track of orders and the dishes included in them.
- `payment` records how an order was paid for and its payment status.
- `delivery_partner` and `delivery` hold information about delivery partners and the progress of a delivery.

I have also included sample records and SQL examples using joins, aggregate functions, subqueries, a CTE and a window function. There are also views, indexes, triggers and transaction examples.

## What you need

- MySQL Server 8.0.18 or newer.
- MySQL Workbench or the MySQL command-line client.

The scripts use MySQL features and do not need any extra software packages.

## Setting up the database

Run the SQL files in the order below:

1. `sql/01_create_tables.sql`
2. `sql/02_insert_data.sql`
3. `sql/03_queries.sql`
4. `sql/04_changes_and_tests.sql`
5. `sql/06_verification.sql`

You can open each file in MySQL Workbench and run it there. If you prefer the terminal, use:

```bash
mysql -u root -p < sql/01_create_tables.sql
mysql -u root -p < sql/02_insert_data.sql
mysql -u root -p < sql/03_queries.sql
mysql -u root -p < sql/04_changes_and_tests.sql
mysql -u root -p < sql/06_verification.sql
```

The optional `sql/05_index_evidence.sql` file contains examples for looking at query execution plans. It uses `EXPLAIN ANALYZE`, which is available in supported MySQL 8.0 versions.

**Please be careful with the first script:** it drops and recreates a database called `food_delivery`. If you already have a database with that name and need its data, back it up or change the script before running it.

## Project files

```text
food-delivery-database/
|
|-- sql/
|   |-- 01_create_tables.sql
|   |-- 02_insert_data.sql
|   |-- 03_queries.sql
|   |-- 04_changes_and_tests.sql
|   |-- 05_index_evidence.sql
|   `-- 06_verification.sql
|
|-- docs/
|   |-- ER_DIAGRAM.md
|   `-- REPORT.md
|
|-- README.md
`-- .gitignore
```

## A few things to know

All the names, restaurants and orders in the database are sample data. This is a database design project, not a live ordering system. It does not connect to real payment services or track delivery partners using GPS.

For the sample data, I used a 10% tax calculation and a default delivery fee of £2.50. These are just example values for the project and can be changed in the SQL if needed.
