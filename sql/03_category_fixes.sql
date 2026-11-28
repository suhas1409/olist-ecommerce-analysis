-- =====================================================================
-- FILE:    04_clean_dates.sql
-- PHASE:   3 - Clean and validate
-- PURPOSE: The import stored dates as TEXT. Convert them to DATETIME so month
--          grouping, date math and sorting by date work.
-- STATUS:  Part 1 (orders) DONE | Part 2 (order_items) PENDING
-- =====================================================================
USE olist_ecommerce;

-- ---------- PART 1: orders (DONE) ----------

-- Safety copy before changing any data. Result: 99,441 rows
CREATE TABLE orders_backup AS SELECT * FROM orders;
SELECT COUNT(*) FROM orders_backup;

-- Look first: orders with a blank delivery date. Result: 2,965
SELECT COUNT(*) AS blank_delivered
FROM orders
WHERE TRIM(order_delivered_customer_date) = '';

-- Workbench blocks UPDATE statements without a key column (error 1175); switch the guard off
SET SQL_SAFE_UPDATES = 0;

-- A blank cell is not a valid date, so turn blanks into NULL first. TRIM also catches
-- cells that contain only spaces.
UPDATE orders SET order_purchase_timestamp = NULL WHERE TRIM(order_purchase_timestamp)      = '';  -- 0 rows (every order has one)
UPDATE orders SET order_approved_at = NULL WHERE TRIM(order_approved_at) = '';  -- 160 rows (never approved)
UPDATE orders SET order_delivered_carrier_date = NULL WHERE TRIM(order_delivered_carrier_date)  = '';  -- 1,783 rows (never shipped)
UPDATE orders SET order_delivered_customer_date = NULL WHERE TRIM(order_delivered_customer_date) = '';  -- 2,965 rows (not delivered)
UPDATE orders SET order_estimated_delivery_date = NULL WHERE TRIM(order_estimated_delivery_date) = '';  -- 0 rows

-- Convert the five text columns to real dates (NULLs stay NULL)
ALTER TABLE orders
  MODIFY order_purchase_timestamp DATETIME,
  MODIFY order_approved_at DATETIME,
  MODIFY order_delivered_carrier_date DATETIME,
  MODIFY order_delivered_customer_date DATETIME,
  MODIFY order_estimated_delivery_date DATETIME;

-- Safety guard back on, because the UPDATEs are finished
SET SQL_SAFE_UPDATES = 1;

-- Check: all five columns should say datetime
DESCRIBE orders;

-- Check: no purchase dates were lost. Result: 0
SELECT COUNT(*) AS missing_purchase_date FROM orders WHERE order_purchase_timestamp IS NULL;

-- Date range covered by the data. TODO: paste the real result here
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders;   -- first: ____  last: ____

-- ---------- PART 2: order_items (PENDING) ----------

-- Check done: shipping_limit_date is TEXT; price and freight_value are DOUBLE (fine for sums)
DESCRIBE order_items;

-- Blank shipping dates. Result: 0, so no blank-to-NULL step is needed
SELECT COUNT(*) AS blank_shipping_dates FROM order_items WHERE TRIM(shipping_limit_date) = '';

-- Remove the leading -- from the next three lines and run them
CREATE TABLE order_items_backup AS SELECT * FROM order_items;   -- expect 112,650 rows
SELECT COUNT(*) FROM order_items_backup;

ALTER TABLE order_items MODIFY shipping_limit_date DATETIME;
DESCRIBE order_items;   -- shipping_limit_date should now say datetime
