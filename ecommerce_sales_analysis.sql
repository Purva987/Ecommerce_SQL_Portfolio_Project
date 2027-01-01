-- E-Commerce Sales Analysis using SQL
-- Compatible with MySQL 8.0+
-- Run this script in MySQL Workbench or another MySQL 8.0 client.

CREATE DATABASE IF NOT EXISTS ecommerce_sales_analysis;
USE ecommerce_sales_analysis;

CREATE TABLE IF NOT EXISTS customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(60),
    state VARCHAR(60),
    signup_date DATE
);

CREATE TABLE IF NOT EXISTS products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(120) NOT NULL,
    category VARCHAR(60),
    unit_price DECIMAL(10,2) NOT NULL,
    stock_quantity INT DEFAULT 0
);

CREATE TABLE IF NOT EXISTS orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    order_status VARCHAR(30) NOT NULL,
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE IF NOT EXISTS order_items (
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    CONSTRAINT fk_items_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id),
    CONSTRAINT fk_items_product
        FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE IF NOT EXISTS payments (
    payment_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    payment_date DATE,
    payment_method VARCHAR(40),
    payment_status VARCHAR(30),
    amount DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- Sample data: fictional records created for portfolio practice.
INSERT INTO customers VALUES
(1,'Aarav Shah','Mumbai','Maharashtra','2024-01-10'),
(2,'Diya Patil','Pune','Maharashtra','2024-01-18'),
(3,'Kabir Mehta','Thane','Maharashtra','2024-02-02'),
(4,'Anaya Joshi','Nashik','Maharashtra','2024-02-15'),
(5,'Ishaan Rao','Bengaluru','Karnataka','2024-03-01'),
(6,'Sara Khan','Hyderabad','Telangana','2024-03-12'),
(7,'Vivaan Desai','Mumbai','Maharashtra','2024-04-08'),
(8,'Myra Kulkarni','Pune','Maharashtra','2024-04-20')
ON DUPLICATE KEY UPDATE customer_name=VALUES(customer_name);

INSERT INTO products VALUES
(101,'Wireless Mouse','Electronics',599.00,80),
(102,'Keyboard','Electronics',1299.00,45),
(103,'Water Bottle','Home & Kitchen',399.00,120),
(104,'Notebook Set','Stationery',249.00,200),
(105,'Desk Lamp','Home & Kitchen',899.00,35),
(106,'USB-C Hub','Electronics',1799.00,25),
(107,'Backpack','Accessories',1499.00,40),
(108,'Pen Pack','Stationery',149.00,300)
ON DUPLICATE KEY UPDATE product_name=VALUES(product_name);

INSERT INTO orders VALUES
(1001,1,'2024-05-02','Delivered'),
(1002,2,'2024-05-04','Delivered'),
(1003,3,'2024-05-07','Cancelled'),
(1004,1,'2024-05-15','Delivered'),
(1005,4,'2024-06-01','Delivered'),
(1006,5,'2024-06-05','Shipped'),
(1007,6,'2024-06-10','Delivered'),
(1008,2,'2024-06-18','Delivered'),
(1009,7,'2024-07-03','Processing'),
(1010,8,'2024-07-08','Delivered'),
(1011,3,'2024-07-12','Delivered'),
(1012,1,'2024-07-20','Delivered')
ON DUPLICATE KEY UPDATE order_status=VALUES(order_status);

INSERT INTO order_items VALUES
(1001,101,2,599.00),(1001,104,1,249.00),
(1002,102,1,1299.00),(1002,108,2,149.00),
(1003,107,1,1499.00),
(1004,106,1,1799.00),(1004,103,2,399.00),
(1005,105,1,899.00),(1005,104,2,249.00),
(1006,107,1,1499.00),(1006,101,1,599.00),
(1007,103,3,399.00),(1007,108,1,149.00),
(1008,102,1,1299.00),(1008,104,3,249.00),
(1009,106,1,1799.00),
(1010,107,1,1499.00),(1010,103,1,399.00),
(1011,101,1,599.00),(1011,108,3,149.00),
(1012,105,1,899.00),(1012,102,1,1299.00)
ON DUPLICATE KEY UPDATE quantity=VALUES(quantity);

INSERT INTO payments VALUES
(5001,1001,'2024-05-02','UPI','Paid',1447.00),
(5002,1002,'2024-05-04','Credit Card','Paid',1597.00),
(5003,1003,'2024-05-07','UPI','Refunded',1499.00),
(5004,1004,'2024-05-15','Debit Card','Paid',2597.00),
(5005,1005,'2024-06-01','UPI','Paid',1397.00),
(5006,1006,'2024-06-05','Net Banking','Pending',2098.00),
(5007,1007,'2024-06-10','UPI','Paid',1346.00),
(5008,1008,'2024-06-18','Credit Card','Paid',2046.00),
(5009,1009,'2024-07-03','UPI','Pending',1799.00),
(5010,1010,'2024-07-08','Debit Card','Paid',1898.00),
(5011,1011,'2024-07-12','UPI','Paid',1046.00),
(5012,1012,'2024-07-20','Credit Card','Paid',2198.00)
ON DUPLICATE KEY UPDATE amount=VALUES(amount);

-- 1. Inspect tables and sample records
SHOW TABLES;
SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM orders;

-- 2. Revenue by month (exclude cancelled orders; count only paid transactions)
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS order_month,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS gross_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN payments p ON o.order_id = p.order_id
WHERE o.order_status <> 'Cancelled'
  AND p.payment_status = 'Paid'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY order_month;

-- 3. Best-selling products by units sold
SELECT pr.product_name,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS sales_value
FROM order_items oi
JOIN products pr ON oi.product_id = pr.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY pr.product_id, pr.product_name
ORDER BY units_sold DESC, sales_value DESC;

-- 4. Revenue by product category
SELECT pr.category,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS category_revenue
FROM order_items oi
JOIN products pr ON oi.product_id = pr.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY pr.category
ORDER BY category_revenue DESC;

-- 5. Customer order summary and customer lifetime spend
SELECT c.customer_id, c.customer_name, c.city,
       COUNT(DISTINCT o.order_id) AS total_orders,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS lifetime_spend
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY lifetime_spend DESC;

-- 6. Average order value (paid orders only)
SELECT ROUND(AVG(order_total), 2) AS average_order_value
FROM (
    SELECT o.order_id, SUM(oi.quantity * oi.unit_price) AS order_total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN payments p ON o.order_id = p.order_id
    WHERE o.order_status <> 'Cancelled'
      AND p.payment_status = 'Paid'
    GROUP BY o.order_id
) AS order_totals;

-- 7. Payment method performance
SELECT payment_method, COUNT(*) AS transaction_count,
       ROUND(SUM(amount), 2) AS total_amount
FROM payments
WHERE payment_status = 'Paid'
GROUP BY payment_method
ORDER BY total_amount DESC;

-- 8. Repeat customers
SELECT c.customer_name, COUNT(o.order_id) AS order_count
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 1
ORDER BY order_count DESC;

-- 9. CTE: top 3 customers by sales
WITH customer_sales AS (
    SELECT c.customer_id, c.customer_name,
           SUM(oi.quantity * oi.unit_price) AS total_sales
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY c.customer_id, c.customer_name
),
ranked_customers AS (
    SELECT customer_id, customer_name, total_sales,
           DENSE_RANK() OVER (ORDER BY total_sales DESC) AS sales_rank
    FROM customer_sales
)
SELECT customer_name, ROUND(total_sales, 2) AS total_sales, sales_rank
FROM ranked_customers
WHERE sales_rank <= 3
ORDER BY sales_rank;

-- 10. Order status distribution
SELECT order_status, COUNT(*) AS order_count
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;
