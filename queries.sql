-- ============================================
-- E-COMMERCE DATABASE QUERIES
-- ============================================

USE ecommerce;

-- ============================================
-- QUERY 1: Retrieve all customers who have placed an order in the last 30 days
-- ============================================
SELECT DISTINCT c.id, c.name, c.email, c.address
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY);


-- ============================================
-- QUERY 2: Get the total amount of all orders placed by each customer
-- ============================================
SELECT c.id, c.name, c.email, SUM(o.total_amount) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name, c.email
ORDER BY total_spent DESC;


-- ============================================
-- QUERY 3: Update the price of Product C to 45.00
-- ============================================
UPDATE products
SET price = 45.00
WHERE name = 'Product C';


-- ============================================
-- QUERY 4: Add a new column discount to the products table
-- ============================================
ALTER TABLE products
ADD COLUMN discount DECIMAL(5, 2) DEFAULT 0.00;


-- ============================================
-- QUERY 5: Retrieve the top 3 products with the highest price
-- ============================================
SELECT id, name, price, description
FROM products
ORDER BY price DESC
LIMIT 3;


-- ============================================
-- QUERY 6: Get the names of customers who have ordered Product A
-- ============================================
-- Note: This requires order_items table (created in normalization step)
-- For now, creating a temporary relationship table for demonstration
CREATE TEMPORARY TABLE IF NOT EXISTS order_items_temp (
    order_id INT,
    product_id INT
);

-- Sample data linking orders to products
INSERT INTO order_items_temp (order_id, product_id) VALUES
(1, 1), (1, 2),
(2, 5),
(3, 1), (3, 3), (3, 4),
(4, 2),
(5, 1), (5, 3),
(6, 4), (6, 5),
(7, 3), (7, 5),
(8, 1), (8, 2), (8, 3);

-- Query to get customers who ordered Product A
SELECT DISTINCT c.id, c.name, c.email
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
INNER JOIN order_items_temp oi ON o.id = oi.order_id
INNER JOIN products p ON oi.product_id = p.id
WHERE p.name = 'Product A';


-- ============================================
-- QUERY 7: Join orders and customers tables to retrieve customer name and order date
-- ============================================
SELECT c.name AS customer_name, o.order_date, o.total_amount, o.id AS order_id
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
ORDER BY o.order_date DESC;


-- ============================================
-- QUERY 8: Retrieve orders with total amount greater than 150.00
-- ============================================
SELECT o.id AS order_id, c.name AS customer_name, o.order_date, o.total_amount
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
WHERE o.total_amount > 150.00
ORDER BY o.total_amount DESC;


-- ============================================
-- QUERY 9: Normalize the database by creating order_items table
-- ============================================

-- Create order_items table
CREATE TABLE IF NOT EXISTS order_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- Insert sample order items data
INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
-- Order 1: Product A (2x) + Product B (2x)
(1, 1, 2, 29.99),
(1, 2, 2, 49.99),
-- Order 2: Product E (1x)
(2, 5, 1, 89.99),
-- Order 3: Product A (1x) + Product C (1x) + Product D (2x)
(3, 1, 1, 29.99),
(3, 3, 1, 45.00),
(3, 4, 2, 19.99),
-- Order 4: Product B (1x)
(4, 2, 1, 49.99),
-- Order 5: Product A (2x) + Product C (3x)
(5, 1, 2, 29.99),
(5, 3, 3, 45.00),
-- Order 6: Product D (2x) + Product E (1x)
(6, 4, 2, 19.99),
(6, 5, 1, 89.99),
-- Order 7: Product C (1x) + Product E (1x)
(7, 3, 1, 45.00),
(7, 5, 1, 89.99),
-- Order 8: Product A (1x) + Product B (1x) + Product C (2x)
(8, 1, 1, 29.99),
(8, 2, 1, 49.99),
(8, 3, 2, 45.00);

-- Verify normalization: Query orders with their items
SELECT o.id AS order_id, c.name AS customer_name, p.name AS product_name, 
       oi.quantity, oi.price, (oi.quantity * oi.price) AS item_total
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
INNER JOIN order_items oi ON o.id = oi.order_id
INNER JOIN products p ON oi.product_id = p.id
ORDER BY o.id, p.name;


-- ============================================
-- QUERY 10: Retrieve the average total of all orders
-- ============================================
SELECT AVG(total_amount) AS average_order_total
FROM orders;
