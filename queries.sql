-- =====================================================
-- Task 3: SQL for Data Analysis  |  Ecommerce_SQL_Database
-- =====================================================


-- ===================== A. SELECT, WHERE, ORDER BY, GROUP BY =====================

--  All customers from Pune, newest signup first (SELECT, WHERE, ORDER BY)
SELECT customer_id, customer_name, city, signup_date
FROM customers
WHERE city = 'Pune'
ORDER BY signup_date DESC;

--  Products priced above 1000, most expensive first
SELECT product_name, category, price
FROM products
WHERE price > 1000
ORDER BY price DESC;

--  Number of orders per status (GROUP BY)
SELECT status, COUNT(*) AS total_orders
FROM orders
GROUP BY status
ORDER BY total_orders DESC;

-- Customers per city (GROUP BY)
SELECT city, COUNT(*) AS customers
FROM customers
GROUP BY city
ORDER BY customers DESC, city;


-- ===================== B. JOINS (INNER, LEFT, RIGHT) =====================

--  INNER JOIN - every order with the customer's name and city
SELECT o.order_id, c.customer_name, c.city, o.order_date, o.status
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
ORDER BY o.order_id;

-- : INNER JOIN across 4 tables - line-level detail with revenue
SELECT o.order_id, c.customer_name, p.product_name, oi.quantity, p.price,
       oi.quantity * p.price AS line_revenue
FROM order_items oi
INNER JOIN orders    o ON o.order_id    = oi.order_id
INNER JOIN customers c ON c.customer_id = o.customer_id
INNER JOIN products  p ON p.product_id  = oi.product_id
ORDER BY o.order_id, p.product_name
LIMIT 12;

-- : LEFT JOIN - all customers, with their DELIVERED orders (NULL = none delivered)
SELECT c.customer_name, o.order_id, o.status
FROM customers c
LEFT JOIN orders o
       ON o.customer_id = c.customer_id AND o.status = 'Delivered'
ORDER BY c.customer_id;

--  LEFT JOIN + IS NULL - customers who have NO delivered order
SELECT c.customer_id, c.customer_name, c.city
FROM customers c
LEFT JOIN orders o
       ON o.customer_id = c.customer_id AND o.status = 'Delivered'
WHERE o.order_id IS NULL;

--  RIGHT JOIN - all orders, with customer name
SELECT c.customer_name, o.order_id, o.order_date
FROM customers c
RIGHT JOIN orders o ON o.customer_id = c.customer_id
ORDER BY o.order_id
LIMIT 8;


-- ===================== C. AGGREGATES (SUM, AVG, COUNT, MIN, MAX) =====================

-- Overall KPIs (excluding cancelled orders)
SELECT COUNT(DISTINCT o.order_id)                       AS orders,
       SUM(oi.quantity)                                 AS units_sold,
       SUM(oi.quantity * p.price)                       AS total_revenue,
       ROUND(AVG(oi.quantity * p.price), 2)             AS avg_line_value
FROM orders o
JOIN order_items oi ON oi.order_id   = o.order_id
JOIN products    p  ON p.product_id  = oi.product_id
WHERE o.status <> 'Cancelled';

-- Revenue by product category
SELECT p.category,
       SUM(oi.quantity)             AS units_sold,
       SUM(oi.quantity * p.price)   AS revenue
FROM order_items oi
JOIN orders   o ON o.order_id   = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status <> 'Cancelled'
GROUP BY p.category
ORDER BY revenue DESC;

--  Top 5 products by revenue
SELECT p.product_name,
       SUM(oi.quantity)           AS units_sold,
       SUM(oi.quantity * p.price) AS revenue
FROM order_items oi
JOIN orders   o ON o.order_id   = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status <> 'Cancelled'
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC
LIMIT 5;

--  Monthly revenue trend
-- (MySQL: DATE_FORMAT(o.order_date,'%Y-%m')
SELECT strftime('%Y-%m', o.order_date)  AS month,
       COUNT(DISTINCT o.order_id)       AS orders,
       SUM(oi.quantity * p.price)       AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id  = o.order_id
JOIN products    p  ON p.product_id = oi.product_id
WHERE o.status <> 'Cancelled'
GROUP BY month
ORDER BY month;

--  Average Revenue Per User (ARPU) = total revenue / number of paying customers
SELECT ROUND(SUM(oi.quantity * p.price) * 1.0 / COUNT(DISTINCT o.customer_id), 2) AS arpu,
       COUNT(DISTINCT o.customer_id)                                              AS paying_customers,
       SUM(oi.quantity * p.price)                                                 AS total_revenue
FROM orders o
JOIN order_items oi ON oi.order_id  = o.order_id
JOIN products    p  ON p.product_id = oi.product_id
WHERE o.status <> 'Cancelled';

--  Revenue per customer (GROUP BY + HAVING: only customers who spent more than 2000)
SELECT c.customer_name, c.city,
       COUNT(DISTINCT o.order_id)  AS orders,
       SUM(oi.quantity * p.price)  AS total_spent
FROM customers c
JOIN orders      o  ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
JOIN products    p  ON p.product_id  = oi.product_id
WHERE o.status <> 'Cancelled'
GROUP BY c.customer_id, c.customer_name, c.city
HAVING SUM(oi.quantity * p.price) > 2000
ORDER BY total_spent DESC;


-- ===================== D. SUBQUERIES =====================

--  Scalar subquery - products priced above the average price
SELECT product_name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;

--  IN subquery - customers who bought anything from the Electronics category
SELECT customer_name, city
FROM customers
WHERE customer_id IN (
    SELECT o.customer_id
    FROM orders o
    JOIN order_items oi ON oi.order_id  = o.order_id
    JOIN products    p  ON p.product_id = oi.product_id
    WHERE p.category = 'Electronics'
)
ORDER BY customer_name;

-- Correlated subquery - each customer's most recent order date
SELECT c.customer_name,
       (SELECT MAX(o.order_date) FROM orders o WHERE o.customer_id = c.customer_id) AS last_order_date
FROM customers c
ORDER BY last_order_date DESC;

--  Subquery in FROM (derived table) - customers whose spend beats the average customer spend
SELECT s.customer_name, s.total_spent
FROM (
    SELECT c.customer_name, SUM(oi.quantity * p.price) AS total_spent
    FROM customers c
    JOIN orders      o  ON o.customer_id = c.customer_id
    JOIN order_items oi ON oi.order_id   = o.order_id
    JOIN products    p  ON p.product_id  = oi.product_id
    WHERE o.status <> 'Cancelled'
    GROUP BY c.customer_id, c.customer_name
) AS s
WHERE s.total_spent > (
    SELECT AVG(t.total_spent) FROM (
        SELECT SUM(oi.quantity * p.price) AS total_spent
        FROM orders o
        JOIN order_items oi ON oi.order_id  = o.order_id
        JOIN products    p  ON p.product_id = oi.product_id
        WHERE o.status <> 'Cancelled'
        GROUP BY o.customer_id
    ) AS t
)
ORDER BY s.total_spent DESC;

--  NOT EXISTS - products that no Pune customer has bought
SELECT p.product_id, p.product_name, p.category
FROM products p
WHERE NOT EXISTS (
    SELECT 1
    FROM order_items oi
    JOIN orders    o ON o.order_id    = oi.order_id
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE oi.product_id = p.product_id AND c.city = 'Pune'
);


-- ===================== E. VIEWS =====================

--  View that flattens the data model into one analysis-ready table
DROP VIEW IF EXISTS vw_order_details;
CREATE VIEW vw_order_details AS
SELECT o.order_id, o.order_date, o.status,
       c.customer_id, c.customer_name, c.city,
       p.product_id, p.product_name, p.category,
       oi.quantity, p.price,
       oi.quantity * p.price AS line_revenue
FROM orders o
JOIN customers   c  ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
JOIN products    p  ON p.product_id  = oi.product_id;

--  View for customer-level summary (non-cancelled orders)
DROP VIEW IF EXISTS vw_customer_summary;
CREATE VIEW vw_customer_summary AS
SELECT customer_id, customer_name, city,
       COUNT(DISTINCT order_id) AS orders,
       SUM(quantity)            AS units,
       SUM(line_revenue)        AS total_spent
FROM vw_order_details
WHERE status <> 'Cancelled'
GROUP BY customer_id, customer_name, city;

--  Query the views - revenue by city
SELECT city, COUNT(*) AS customers, SUM(total_spent) AS revenue
FROM vw_customer_summary
GROUP BY city
ORDER BY revenue DESC;

--  Query the view - top customers
SELECT customer_name, city, orders, total_spent
FROM vw_customer_summary
ORDER BY total_spent DESC
LIMIT 5;


-- ===================== F. NULL HANDLING =====================

--  COALESCE replaces NULLs created by the LEFT JOIN
SELECT c.customer_name,
       COALESCE(CAST(o.order_id AS TEXT), 'No delivered order') AS delivered_order
FROM customers c
LEFT JOIN orders o
       ON o.customer_id = c.customer_id AND o.status = 'Delivered'
ORDER BY c.customer_id
LIMIT 10;

--  Aggregates ignore NULLs, COUNT(*) vs COUNT(column) shows the difference
SELECT COUNT(*)          AS rows_returned,
       COUNT(o.order_id) AS rows_with_order
FROM customers c
LEFT JOIN orders o
       ON o.customer_id = c.customer_id AND o.status = 'Delivered';


-- ===================== G. INDEXES & QUERY OPTIMIZATION =====================

--  Execution plan BEFORE indexes (SCAN = full table scan)
EXPLAIN QUERY PLAN
SELECT o.order_id, o.order_date
FROM orders o
WHERE o.customer_id = 3;

--  Create indexes on foreign-key / filter columns
CREATE INDEX IF NOT EXISTS idx_orders_customer    ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_status_date ON orders(status, order_date);
CREATE INDEX IF NOT EXISTS idx_items_order        ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_items_product      ON order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_customers_city     ON customers(city);
SELECT name AS index_name, tbl_name AS table_name
FROM sqlite_master
WHERE type = 'index' AND name LIKE 'idx_%'
ORDER BY tbl_name, name;

--  Execution plan AFTER indexes (SEARCH ... USING INDEX)
EXPLAIN QUERY PLAN
SELECT o.order_id, o.order_date
FROM orders o
WHERE o.customer_id = 3;

--  Plan for a join query using the new indexes
EXPLAIN QUERY PLAN
SELECT c.customer_name, SUM(oi.quantity * p.price) AS revenue
FROM customers c
JOIN orders      o  ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
JOIN products    p  ON p.product_id  = oi.product_id
WHERE c.city = 'Pune'
GROUP BY c.customer_name;

-- Order amount = SUM(quantity * price) of that order's items. Cancelled orders excluded.

--  Display all customers
SELECT * FROM customers;

--  Find orders above Rs 1,000
SELECT o.order_id, o.order_date, o.status, SUM(oi.quantity * p.price) AS order_amount
FROM orders o
JOIN order_items oi ON oi.order_id  = o.order_id
JOIN products    p  ON p.product_id = oi.product_id
WHERE o.status <> 'Cancelled'
GROUP BY o.order_id, o.order_date, o.status
HAVING SUM(oi.quantity * p.price) > 1000;

--  Sort orders by amount (highest first)
SELECT o.order_id, o.order_date, SUM(oi.quantity * p.price) AS order_amount
FROM orders o
JOIN order_items oi ON oi.order_id  = o.order_id
JOIN products    p  ON p.product_id = oi.product_id
WHERE o.status <> 'Cancelled'
GROUP BY o.order_id, o.order_date
ORDER BY order_amount DESC;

--  Calculate sales by city
SELECT c.city, SUM(oi.quantity * p.price) AS total_sales
FROM customers c
JOIN orders      o  ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
JOIN products    p  ON p.product_id  = oi.product_id
WHERE o.status <> 'Cancelled'
GROUP BY c.city
ORDER BY total_sales DESC;

--  Count total customers
SELECT COUNT(*) AS total_customers FROM customers;

--  Calculate total revenue
SELECT SUM(oi.quantity * p.price) AS total_revenue
FROM orders o
JOIN order_items oi ON oi.order_id  = o.order_id
JOIN products    p  ON p.product_id = oi.product_id
WHERE o.status <> 'Cancelled';

--  Calculate average order value
SELECT ROUND(AVG(order_amount), 2) AS avg_order_value
FROM (
    SELECT o.order_id, SUM(oi.quantity * p.price) AS order_amount
    FROM orders o
    JOIN order_items oi ON oi.order_id  = o.order_id
    JOIN products    p  ON p.product_id = oi.product_id
    WHERE o.status <> 'Cancelled'
    GROUP BY o.order_id
) AS order_totals;

--   Find orders above average order value
SELECT t.order_id, t.order_amount
FROM (
    SELECT o.order_id, SUM(oi.quantity * p.price) AS order_amount
    FROM orders o
    JOIN order_items oi ON oi.order_id  = o.order_id
    JOIN products    p  ON p.product_id = oi.product_id
    WHERE o.status <> 'Cancelled'
    GROUP BY o.order_id
) AS t
WHERE t.order_amount > (
    SELECT AVG(order_amount) FROM (
        SELECT SUM(oi.quantity * p.price) AS order_amount
        FROM orders o
        JOIN order_items oi ON oi.order_id  = o.order_id
        JOIN products    p  ON p.product_id = oi.product_id
        WHERE o.status <> 'Cancelled'
        GROUP BY o.order_id
    )
)
ORDER BY t.order_amount DESC;
