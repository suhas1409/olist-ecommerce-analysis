-- =====================================================================
-- FILE:    23_view_fact_sales_promised_days.sql
-- PHASE:   5 - Prepare data for Power BI (addition)
-- PURPOSE: Add promised_days (the promised delivery time) to the fact view.
--          It replaces the view in file 20. All earlier columns are unchanged.
-- NOTE:    promised_days is NULL for the 8 delivered orders without a delivery date,
--          so promised and actual averages use the same orders (96,470).
-- =====================================================================
USE olist_ecommerce;

CREATE OR REPLACE VIEW vw_fact_sales AS
WITH order_review AS (
    SELECT order_id, AVG(review_score) AS review_score
    FROM order_reviews
    GROUP BY order_id
)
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
            ELSE DATEDIFF(o.order_estimated_delivery_date, o.order_purchase_timestamp)
       END AS promised_days,
       CASE WHEN o.order_delivered_customer_date IS NULL THEN NULL
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1
            ELSE 0 END AS is_late,
       r.review_score
FROM orders o
JOIN customers c    ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
LEFT JOIN order_review r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered';

-- Check 1: nothing existing may change
-- Expected: 110,197 rows | 96,478 orders | 13,221,498.11 revenue | 95,832 reviewed orders
SELECT COUNT(*)                 AS item_rows,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(price), 2)     AS revenue,
       COUNT(DISTINCT CASE WHEN review_score IS NOT NULL THEN order_id END) AS reviewed_orders
FROM vw_fact_sales;

-- Check 2: average promised days per ORDER, as in Phase 4. Expected: 24.4
-- (one value per order first, because an order with 3 items has 3 rows)
SELECT ROUND(AVG(promised_days), 1) AS avg_promised_days
FROM (SELECT order_id, MAX(promised_days) AS promised_days
      FROM vw_fact_sales
      WHERE promised_days IS NOT NULL
      GROUP BY order_id) t;