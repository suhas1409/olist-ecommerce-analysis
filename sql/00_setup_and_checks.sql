-- =====================================================================
-- FILE:    00_setup_and_checks.sql
-- PHASE:   1 - Set up and load
-- PURPOSE: Create the database and confirm every table has the right row count.
-- STATUS:  DONE
-- RUN:     Safe to run any time (it only reads data).
-- =====================================================================

-- Create the project database (run once; error "database exists" is harmless)
CREATE DATABASE olist_ecommerce;

-- Select the database. Every other file starts with this line.
USE olist_ecommerce;

-- List the tables. Expected: 9 tables (plus orders_backup once Phase 3 has run)
SHOW TABLES;

-- Row count of every table in one result
-- Expected: orders 99,441 | order_items 112,650 | customers 99,441 | products 32,951
-- order_payments 103,886 | sellers 3,095 | order_reviews 99,224
-- category_translation 73 (71 + 2 added later) | geolocation 1,000,163
SELECT 'orders' AS table_name, COUNT(*) AS total_rows FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation; 