-- =====================================================================
-- FILE:    04_clean_dates.sql
-- PHASE:   3 - Clean and validate
-- PURPOSE: Convert text dates to DATETIME so date math and month grouping work.
-- STATUS:  orders = DONE | order_items = PENDING (run Part 2 next)
-- =====================================================================
USE olist_ecommerce;

-- ---------- PART 1: orders (DONE) ----------
CREATE TABLE orders_backup AS SELECT * FROM orders;     -- backup, 99,441 rows

SET SQL_SAFE_UPDATES = 0;                               -- allow UPDATE without a key
-- Blank cells are not valid dates, so turn them into NULL first.
UPDATE orders SET order_purchase_timestamp      = NULL WHERE TRIM(order_purchase_timestamp)      = ''; -- 0 rows
UPDATE orders SET order_approved_at             = NULL WHERE TRIM(order_approved_at)             = ''; -- 160 rows
UPDATE orders SET order_delivered_carrier_date  = NULL WHERE TRIM(order_delivered_carrier_date)  = ''; -- 1,783 rows
UPDATE orders SET order_delivered_customer_date = NULL WHERE TRIM(order_delivered_customer_date) = ''; -- 2,965 rows
UPDATE orders SET order_estimated_delivery_date = NULL WHERE TRIM(order_estimated_delivery_date) = ''; -- 0 rows

ALTER TABLE orders
  MODIFY order_purchase_timestamp      DATETIME,
  MODIFY order_approved_at             DATETIME,
  MODIFY order_delivered_carrier_date  DATETIME,
  MODIFY order_delivered_customer_date DATETIME,
  MODIFY order_estimated_delivery_date DATETIME;
SET SQL_SAFE_UPDATES = 1;

-- ---------- PART 2: order_items (PENDING - not run yet) ----------
-- shipping_limit_date is text and has 0 blanks, so no NULL step is needed.
-- CREATE TABLE order_items_backup AS SELECT * FROM order_items;   -- expect 112,650
-- ALTER TABLE order_items MODIFY shipping_limit_date DATETIME;
-- DESCRIBE order_items;                                            -- should say datetime
