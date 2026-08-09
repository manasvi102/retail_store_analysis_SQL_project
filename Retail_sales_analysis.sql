CREATE DATABASE retail_sales_db;

USE retail_sales_db;

describe retail_store_sales;

SELECT
    SUM(CASE WHEN `Item` IS NULL OR `Item` = '' THEN 1 ELSE 0 END) AS missing_item,
    SUM(CASE WHEN `Price Per Unit` IS NULL THEN 1 ELSE 0 END) AS missing_price,
    SUM(CASE WHEN `Quantity` IS NULL THEN 1 ELSE 0 END) AS missing_qty,
    SUM(CASE WHEN `Total Spent` IS NULL THEN 1 ELSE 0 END) AS missing_total,
    SUM(CASE WHEN `Discount Applied` IS NULL OR `Discount Applied` = '' THEN 1 ELSE 0 END) AS missing_discount
FROM retail_store_sales;

SET SQL_SAFE_UPDATES = 0;

UPDATE retail_store_sales SET Item = NULL WHERE Item = '';

UPDATE retail_store_sales SET `Price Per Unit` = NULL WHERE `Price Per Unit` = '';

UPDATE retail_store_sales SET Quantity = NULL WHERE Quantity = '';

UPDATE retail_store_sales SET `Total Spent` = NULL WHERE `Total Spent` = '';

UPDATE retail_store_sales SET `Discount Applied`  = NULL WHERE `Discount Applied`  = '';

UPDATE retail_store_sales
SET `Quantity` = `Total Spent` / `Price Per Unit`
WHERE `Quantity` IS NULL
  AND `Total Spent` IS NOT NULL
  AND `Price Per Unit` IS NOT NULL
  AND `Price Per Unit` <> 0;
 
UPDATE retail_store_sales
SET `Price Per Unit` = `Total Spent` / `Quantity`
WHERE `Price Per Unit` IS NULL
  AND `Total Spent` IS NOT NULL
  AND `Quantity` IS NOT NULL
  AND `Quantity` <> 0;
 
UPDATE retail_store_sales
SET `Total Spent` = `Quantity` * `Price Per Unit`
WHERE `Total Spent` IS NULL
  AND `Quantity` IS NOT NULL
  AND `Price Per Unit` IS NOT NULL;

UPDATE retail_store_sales SET Item = 'Unknown' WHERE Item IS NULL;

UPDATE retail_store_sales SET `Discount Applied` = 'Unknown' WHERE `Discount Applied` IS NULL;

SELECT COUNT(*) AS unfixable_rows
FROM retail_store_sales
WHERE Quantity IS NULL AND `Price Per Unit` IS NULL AND `Total Spent` IS NULL;
 
DELETE FROM retail_store_sales
WHERE Quantity IS NULL AND `Price Per Unit` IS NULL AND `Total Spent` IS NULL;


ALTER TABLE retail_store_sales
MODIFY COLUMN `Price Per Unit` DECIMAL(10,2),
MODIFY COLUMN Quantity INT,
MODIFY COLUMN `Total Spent` DECIMAL(10,2),
MODIFY COLUMN `Transaction Date` DATE;
 
SELECT COUNT(*) AS total_rows FROM retail_store_sales;

SHOW COLUMNS FROM retail_store_sales;

# What is the total revenue generated?
SELECT SUM(`Total spent`) AS total_revenue FROM retail_store_sales;

# How many transactions were recorded in total?
SELECT COUNT(*) AS total_transactions FROM retail_store_sales;

 # What is the average amount spent per transaction (average order value)?
SELECT ROUND(AVG(`Total spent`), 2) AS avg_order_value FROM retail_store_sales;

# Which category generated the highest total revenue?
SELECT category, SUM(`Total spent`) AS revenue
FROM retail_store_sales
GROUP BY category
ORDER BY revenue DESC
LIMIT 1;

# Which item sold the most units (excluding unknown items)?
SELECT item, SUM(quantity) AS total_units_sold
FROM retail_store_sales
WHERE item != 'Unknown'
GROUP BY item
ORDER BY total_units_sold DESC
LIMIT 1;

# What is the total revenue broken down by payment method?
SELECT `Payment Method`, SUM(`Total spent`) AS revenue
FROM retail_store_sales
GROUP BY `Payment Method`
ORDER BY revenue DESC;

# What is the total revenue broken down by location (Online vs In-store)?
SELECT location, SUM(`Total spent`) AS revenue
FROM retail_store_sales
GROUP BY location
ORDER BY revenue DESC;

# How many unique customers made a purchase?
SELECT COUNT(DISTINCT `Customer ID`) AS unique_customers
FROM retail_store_sales;

# Who are the top 5 customers by total amount spent?
SELECT `Customer ID`, SUM(`Total spent`) AS total_spent
FROM retail_store_sales
GROUP BY `Customer ID`
ORDER BY total_spent DESC
LIMIT 5;

# How do transaction count and revenue split by whether a discount was applied?
SELECT `Discount Applied`, COUNT(*) AS num_transactions, SUM(`Total spent`) AS revenue
FROM retail_store_sales
GROUP BY `Discount Applied`
ORDER BY revenue DESC;