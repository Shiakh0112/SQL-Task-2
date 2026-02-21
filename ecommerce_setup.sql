-- ============================================
-- E-COMMERCE DATABASE SETUP
-- ============================================

-- Create database
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- ============================================
-- TABLE CREATION
-- ============================================

-- Create customers table
CREATE TABLE customers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    address TEXT
);

-- Create orders table
CREATE TABLE orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
);

-- Create products table
CREATE TABLE products (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    description TEXT
);

-- ============================================
-- INSERT SAMPLE DATA
-- ============================================

-- Insert customers
INSERT INTO customers (name, email, address) VALUES
('John Doe', 'john.doe@email.com', '123 Main St, New York, NY'),
('Jane Smith', 'jane.smith@email.com', '456 Oak Ave, Los Angeles, CA'),
('Bob Johnson', 'bob.johnson@email.com', '789 Pine Rd, Chicago, IL'),
('Alice Williams', 'alice.williams@email.com', '321 Elm St, Houston, TX'),
('Charlie Brown', 'charlie.brown@email.com', '654 Maple Dr, Phoenix, AZ');

-- Insert products
INSERT INTO products (name, price, description) VALUES
('Product A', 29.99, 'High-quality product A with excellent features'),
('Product B', 49.99, 'Premium product B for professional use'),
('Product C', 39.99, 'Versatile product C suitable for all needs'),
('Product D', 19.99, 'Budget-friendly product D'),
('Product E', 89.99, 'Luxury product E with advanced technology');

-- Insert orders (mix of recent and older orders)
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, DATE_SUB(CURDATE(), INTERVAL 5 DAY), 159.98),
(2, DATE_SUB(CURDATE(), INTERVAL 10 DAY), 89.99),
(3, DATE_SUB(CURDATE(), INTERVAL 15 DAY), 129.97),
(1, DATE_SUB(CURDATE(), INTERVAL 20 DAY), 49.99),
(4, DATE_SUB(CURDATE(), INTERVAL 25 DAY), 199.98),
(5, DATE_SUB(CURDATE(), INTERVAL 45 DAY), 79.98),
(2, DATE_SUB(CURDATE(), INTERVAL 60 DAY), 139.99),
(3, DATE_SUB(CURDATE(), INTERVAL 8 DAY), 169.97);
