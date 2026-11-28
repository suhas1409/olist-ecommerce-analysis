-- =====================================================================
-- FILE:    20_view_fact_sales_with_reviews.sql
-- PHASE:   5 - Prepare data for Power BI
-- PURPOSE: Add the review score to the fact view. It replaces the view in file 15.
-- =====================================================================
USE olist_ecommerce;

-- order_review: a few orders have several reviews, so average the score per order.
--   One row per order means the LEFT JOIN cannot add rows.
-- LEFT JOIN: orders without a review keep their rows, with review_score NULL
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
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1
            ELSE 0 END AS is_late,
       r.review_score
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
LEFT JOIN order_review r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered';

-- Reconciliation check: the first three values must not change
-- Expected: 110,197 rows | 96,478 orders | 13,221,498.11 revenue
-- reviewed_orders: a little over 95,824 (the orders with a review)
SELECT COUNT(*) AS item_rows,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(price), 2) AS revenue,
       COUNT(DISTINCT CASE WHEN review_score IS NOT NULL THEN order_id END) AS reviewed_orders
FROM vw_fact_sales;