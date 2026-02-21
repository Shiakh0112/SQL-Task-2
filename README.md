# E-Commerce Database System

A complete MySQL database implementation for managing a simple e-commerce system with customers, orders, and products.

## 📋 Table of Contents
- [Overview](#overview)
- [Database Structure](#database-structure)
- [Installation](#installation)
- [Usage](#usage)
- [Queries Explained](#queries-explained)
- [Database Normalization](#database-normalization)

## 🎯 Overview

This project implements a relational database system for an e-commerce platform with the following features:
- Customer management
- Product catalog
- Order processing
- Order items tracking (normalized structure)

## 🗄️ Database Structure

### Database Name: `ecommerce`

### Tables

#### 1. **customers**
| Column  | Type         | Constraints                    |
|---------|--------------|--------------------------------|
| id      | INT          | PRIMARY KEY, AUTO_INCREMENT    |
| name    | VARCHAR(100) | NOT NULL                       |
| email   | VARCHAR(100) | UNIQUE, NOT NULL               |
| address | TEXT         |                                |

#### 2. **orders**
| Column       | Type          | Constraints                              |
|--------------|---------------|------------------------------------------|
| id           | INT           | PRIMARY KEY, AUTO_INCREMENT              |
| customer_id  | INT           | FOREIGN KEY → customers(id), NOT NULL    |
| order_date   | DATE          | NOT NULL                                 |
| total_amount | DECIMAL(10,2) | NOT NULL                                 |

#### 3. **products**
| Column      | Type          | Constraints                 |
|-------------|---------------|-----------------------------|
| id          | INT           | PRIMARY KEY, AUTO_INCREMENT |
| name        | VARCHAR(100)  | NOT NULL                    |
| price       | DECIMAL(10,2) | NOT NULL                    |
| description | TEXT          |                             |
| discount    | DECIMAL(5,2)  | DEFAULT 0.00                |

#### 4. **order_items** (Normalized Structure)
| Column     | Type          | Constraints                              |
|------------|---------------|------------------------------------------|
| id         | INT           | PRIMARY KEY, AUTO_INCREMENT              |
| order_id   | INT           | FOREIGN KEY → orders(id), NOT NULL       |
| product_id | INT           | FOREIGN KEY → products(id), NOT NULL     |
| quantity   | INT           | NOT NULL, DEFAULT 1                      |
| price      | DECIMAL(10,2) | NOT NULL                                 |

## 🚀 Installation

### Prerequisites
- MySQL Server 5.7 or higher
- MySQL Workbench (optional, for GUI)
- Command line access to MySQL

### Setup Steps

1. **Clone or download the project files**
   ```
   ecommerce_setup.sql
   queries.sql
   README.md
   ```

2. **Open MySQL Command Line or MySQL Workbench**

3. **Run the setup script**
   ```bash
   mysql -u root -p < ecommerce_setup.sql
   ```
   Or in MySQL Workbench: File → Open SQL Script → Select `ecommerce_setup.sql` → Execute

4. **Verify database creation**
   ```sql
   SHOW DATABASES;
   USE ecommerce;
   SHOW TABLES;
   ```

## 💻 Usage

### Running Queries

Execute the queries file:
```bash
mysql -u root -p ecommerce < queries.sql
```

Or run individual queries from `queries.sql` in your MySQL client.

### Sample Data Included

- **5 Customers**: John Doe, Jane Smith, Bob Johnson, Alice Williams, Charlie Brown
- **5 Products**: Product A through E with varying prices
- **8 Orders**: Distributed across different dates and customers

## 📊 Queries Explained

### Query 1: Recent Customers (Last 30 Days)
```sql
SELECT DISTINCT c.id, c.name, c.email, c.address
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY);
```
**Purpose**: Identifies active customers who placed orders in the last month.  
**Use Case**: Marketing campaigns, customer engagement analysis.

---

### Query 2: Total Spending Per Customer
```sql
SELECT c.id, c.name, c.email, SUM(o.total_amount) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name, c.email
ORDER BY total_spent DESC;
```
**Purpose**: Calculates lifetime value of each customer.  
**Use Case**: Identifying VIP customers, loyalty programs.

---

### Query 3: Update Product Price
```sql
UPDATE products
SET price = 45.00
WHERE name = 'Product C';
```
**Purpose**: Modifies the price of a specific product.  
**Use Case**: Price adjustments, promotions, market changes.

---

### Query 4: Add Discount Column
```sql
ALTER TABLE products
ADD COLUMN discount DECIMAL(5, 2) DEFAULT 0.00;
```
**Purpose**: Extends the products table to support discount functionality.  
**Use Case**: Sales promotions, clearance events.

---

### Query 5: Top 3 Most Expensive Products
```sql
SELECT id, name, price, description
FROM products
ORDER BY price DESC
LIMIT 3;
```
**Purpose**: Retrieves premium products.  
**Use Case**: Featured products section, luxury catalog.

---

### Query 6: Customers Who Ordered Product A
```sql
SELECT DISTINCT c.id, c.name, c.email
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
INNER JOIN order_items oi ON o.id = oi.order_id
INNER JOIN products p ON oi.product_id = p.id
WHERE p.name = 'Product A';
```
**Purpose**: Finds customers interested in a specific product.  
**Use Case**: Targeted marketing, product recommendations.

---

### Query 7: Customer Orders with Details
```sql
SELECT c.name AS customer_name, o.order_date, o.total_amount, o.id AS order_id
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
ORDER BY o.order_date DESC;
```
**Purpose**: Comprehensive view of all orders with customer information.  
**Use Case**: Order management, customer service.

---

### Query 8: High-Value Orders (>$150)
```sql
SELECT o.id AS order_id, c.name AS customer_name, o.order_date, o.total_amount
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id
WHERE o.total_amount > 150.00
ORDER BY o.total_amount DESC;
```
**Purpose**: Identifies premium orders.  
**Use Case**: Priority shipping, special handling, fraud detection.

---

### Query 9: Database Normalization
```sql
CREATE TABLE IF NOT EXISTS order_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);
```
**Purpose**: Implements proper database normalization by separating order items.  
**Benefits**:
- Eliminates data redundancy
- Allows multiple products per order
- Maintains historical pricing
- Improves data integrity

**Before Normalization**: Orders table contained total_amount only  
**After Normalization**: order_items table tracks individual products, quantities, and prices

---

### Query 10: Average Order Value
```sql
SELECT AVG(total_amount) AS average_order_total
FROM orders;
```
**Purpose**: Calculates the average order value across all orders.  
**Use Case**: Business metrics, performance tracking, pricing strategy.

---

## 🔄 Database Normalization

### Why Normalize?

The original design had a limitation: the `orders` table only stored `total_amount` without tracking which products were in each order.

### Normalization Solution

Created `order_items` table to establish a many-to-many relationship between orders and products:

**Benefits**:
1. **Multiple Products Per Order**: Each order can contain multiple products
2. **Historical Pricing**: Stores the price at time of purchase
3. **Quantity Tracking**: Records how many units of each product
4. **Data Integrity**: Prevents data anomalies and redundancy
5. **Flexible Queries**: Enables detailed product-level analysis

### Relationship Diagram
```
customers (1) ──→ (N) orders (1) ──→ (N) order_items (N) ──→ (1) products
```

## 📈 Sample Queries Results

### Expected Output Examples

**Query 1 Result**: 4-5 customers who ordered recently  
**Query 2 Result**: Customer spending ranging from $49.99 to $350+  
**Query 5 Result**: Product E ($89.99), Product B ($49.99), Product C ($45.00)  
**Query 10 Result**: Average order value approximately $125-135

## 🛠️ Troubleshooting

### Common Issues

1. **Foreign Key Constraint Errors**
   - Ensure parent records exist before inserting child records
   - Check that referenced IDs are valid

2. **Date Calculation Issues**
   - Verify system date is correct
   - Adjust INTERVAL values if needed for testing

3. **Duplicate Email Errors**
   - Email field has UNIQUE constraint
   - Use different email addresses for each customer

## 📝 Notes

- All queries use MySQL syntax
- Sample data includes orders from various dates for testing time-based queries
- The `discount` column is added but not populated (defaults to 0.00)
- Foreign keys use `ON DELETE CASCADE` for automatic cleanup

## 🎓 Learning Outcomes

This project demonstrates:
- Database design principles
- Primary and foreign key relationships
- Data normalization (3NF)
- CRUD operations (Create, Read, Update, Delete)
- JOIN operations (INNER JOIN, LEFT JOIN)
- Aggregate functions (SUM, AVG)
- Date functions (DATE_SUB, CURDATE)
- Subqueries and complex queries

## 📄 License

This is an educational project for learning SQL and database design.

---

**Created for**: SQL Assignment 14  
**Database**: MySQL  
**Version**: 1.0
