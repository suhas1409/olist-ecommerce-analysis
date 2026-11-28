-- =====================================================================
-- FILE:    05_quality_checks.sql
-- PHASE:   3 - Clean and validate
-- PURPOSE: Confirm the data can be trusted before any analysis. These results go
--          into the "data cleaning" section of the README.
-- STATUS:  PENDING. Paste each result after its query as a comment (-- result).
-- =====================================================================
USE olist_ecommerce;

-- 1. Duplicate product IDs. Expected: no rows.
SELECT product_id, COUNT(*) AS duplicate_count
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1; -- no rows

-- 2. Products with a NULL product_id. Expected: 0 
SELECT COUNT(*) AS null_product_ids FROM products WHERE product_id IS NULL; -- 0

-- 3. Orders with no items (no revenue). Expected: about 700
SELECT COUNT(*) AS orders_without_items
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL; -- 775

-- 4. Items pointing to a missing product (their revenue would vanish from joins). Expected: 0
SELECT COUNT(*) AS orphan_items
FROM order_items oi
LEFT JOIN products p ON oi.product_id = p.product_id
WHERE p.product_id IS NULL; -- 0

-- 5. Order status breakdown. About 97% should be 'delivered'; revenue uses 'delivered' only
SELECT order_status, COUNT(*) AS orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC; 

-- 6. Date range, now that the dates are real. Paste the real first and last dates
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders; -- 2016-09-04 21:15:19	2018-10-17 17:30:18

-- Which statuses do the 775 item-less orders have?
-- Expected: almost all 'unavailable' or 'canceled'. A 'delivered' row would be a data problem
SELECT o.order_status, COUNT(*) AS orders_without_items
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL
GROUP BY o.order_status
ORDER BY orders_without_items DESC;
