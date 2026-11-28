-- =====================================================================
-- FILE:    15_view_fact_sales.sql
-- PHASE:   5 - Prepare data for Power BI
-- PURPOSE: The central fact table of the star schema: one row per order item.
-- DEFINITION: delivered orders only, so it matches every number so far.
-- NOTE:    CREATE OR REPLACE VIEW can be re-run safely.
-- =====================================================================
USE olist_ecommerce;

-- DATE(): keeps only the day, which is what Power BI's date table will relate to
-- customer_unique_id: the real person, so Power BI counts customers correctly
-- delivery_days: days from purchase to delivery
-- is_late: 1 = delivered after the promised date, 0 = on time,
--   NULL = no delivery date (8 orders), so they are not wrongly counted as on time
CREATE OR REPLACE VIEW vw_fact_sales AS
SELECT oi.order_id,
       oi.order_item_id,
       DATE(o.order_purchase_timestamp) AS order_date,
       c.customer_unique_id,
       oi.product_id,
       oi.seller_id,
       oi.price,
       oi.freight_value,
       DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) AS delivery_days,
       CASE WHEN o.order_delivered_customer_date IS NULL THEN NULL
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1
            ELSE 0 END AS is_late
FROM orders o
JOIN customers c    ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';
-- Reconciliation check: this must match your earlier results
-- Expected: orders = 96,478 and revenue = 13,221,498.11
SELECT COUNT(*)                 AS item_rows,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(price), 2)     AS revenue
FROM vw_fact_sales;