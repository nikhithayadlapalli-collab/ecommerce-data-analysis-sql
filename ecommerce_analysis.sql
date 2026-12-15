-- ============================================================================
-- PROJECT: E-Commerce Sales & Customer Behavior Analysis (SQL)
-- AUTHOR: Sai Nikhitha Yadlapalli
-- DESCRIPTION: Relational database design and analytical SQL queries to track
--              revenue trends, customer segmentation, and product performance.
-- ============================================================================

DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;

-- 1. CREATE TABLES
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50),
    signup_date DATE
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50),
    unit_price DECIMAL(10, 2)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    product_id INT,
    order_date DATE,
    quantity INT,
    discount DECIMAL(5, 2),
    order_status VARCHAR(20),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 2. INSERT SAMPLE DATA
INSERT INTO customers VALUES
(101, 'Ananya Sharma', 'Hyderabad', '2026-01-12'),
(102, 'Rahul Verma', 'Bengaluru', '2026-01-25'),
(103, 'Priya Nair', 'Chennai', '2026-02-04'),
(104, 'Karthik Reddy', 'Visakhapatnam', '2026-02-18'),
(105, 'Sneha Patel', 'Mumbai', '2026-03-02'),
(106, 'Vikram Joshi', 'Hyderabad', '2026-03-15');

INSERT INTO products VALUES
(1, 'Wireless Noise-Canceling Headphones', 'Electronics', 4500.00),
(2, 'Ergonomic Laptop Stand', 'Accessories', 1200.00),
(3, 'Mechanical Gaming Keyboard', 'Electronics', 3800.00),
(4, 'Cotton Casual Shirt', 'Apparel', 1100.00),
(5, 'Running Sports Shoes', 'Footwear', 2900.00),
(6, 'Smart Fitness Band', 'Electronics', 2200.00);

INSERT INTO orders VALUES
(1001, 101, 1, '2026-04-02', 1, 200.00, 'Delivered'),
(1002, 102, 3, '2026-04-05', 2, 300.00, 'Delivered'),
(1003, 103, 4, '2026-04-12', 3, 0.00, 'Delivered'),
(1004, 101, 2, '2026-05-01', 2, 100.00, 'Delivered'),
(1005, 104, 5, '2026-05-10', 1, 150.00, 'Cancelled'),
(1006, 105, 1, '2026-05-18', 2, 500.00, 'Delivered'),
(1007, 102, 6, '2026-06-03', 1, 0.00, 'Delivered'),
(1008, 106, 3, '2026-06-11', 1, 200.00, 'Delivered'),
(1009, 104, 2, '2026-06-20', 3, 150.00, 'Delivered'),
(1010, 101, 5, '2026-07-04', 1, 100.00, 'Delivered');

-- ============================================================================
-- 3. BUSINESS ANALYSIS QUERIES
-- ============================================================================

-- Q1: Total Net Revenue & Total Delivered Orders
SELECT 
    COUNT(o.order_id) AS total_delivered_orders,
    SUM((p.unit_price * o.quantity) - o.discount) AS total_net_revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered';

-- Q2: Category-Wise Revenue & Units Sold
SELECT 
    p.category,
    SUM(o.quantity) AS total_units_sold,
    SUM((p.unit_price * o.quantity) - o.discount) AS category_revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category
ORDER BY category_revenue DESC;

-- Q3: City-Wise Sales Performance
SELECT 
    c.city,
    COUNT(DISTINCT o.customer_id) AS active_customers,
    SUM((p.unit_price * o.quantity) - o.discount) AS city_revenue
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY c.city
ORDER BY city_revenue DESC;

-- Q4: Customer Spending Segmentation
SELECT 
    c.customer_id,
    c.customer_name,
    SUM((p.unit_price * o.quantity) - o.discount) AS total_spent,
    CASE 
        WHEN SUM((p.unit_price * o.quantity) - o.discount) >= 8000 THEN 'High-Value Customer'
        WHEN SUM((p.unit_price * o.quantity) - o.discount) BETWEEN 4000 AND 7999 THEN 'Regular Customer'
        ELSE 'Occasional Buyer'
    END AS customer_segment
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;

-- Q5: Monthly Revenue Trend
SELECT 
    SUBSTR(CAST(o.order_date AS VARCHAR(10)), 1, 7) AS order_month,
    COUNT(o.order_id) AS orders_count,
    SUM((p.unit_price * o.quantity) - o.discount) AS monthly_revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY SUBSTR(CAST(o.order_date AS VARCHAR(10)), 1, 7)
ORDER BY order_month;

-- Q6: Top-Selling Product Within Each Category
SELECT 
    category,
    product_name,
    product_revenue,
    RANK() OVER (PARTITION BY category ORDER BY product_revenue DESC) AS category_rank
FROM (
    SELECT 
        p.category,
        p.product_name,
        SUM((p.unit_price * o.quantity) - o.discount) AS product_revenue
    FROM orders o
    JOIN products p ON o.product_id = p.product_id
    WHERE o.order_status = 'Delivered'
    GROUP BY p.category, p.product_name
) ranked_products;

-- Q7: Order Cancellation Rate (%)
SELECT 
    ROUND(
        100.0 * SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 
        2
    ) AS cancellation_rate_percent
FROM orders;
