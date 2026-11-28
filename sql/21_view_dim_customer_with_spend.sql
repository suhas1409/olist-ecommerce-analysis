-- =====================================================================
-- FILE:    21_view_dim_customer_with_spend.sql
-- PHASE:   5 - Prepare data for Power BI (addition)
-- PURPOSE: Add frequency, monetary and spend_decile to the customer dimension.
--          It replaces the view in file 19. Safe to re-run.
-- =====================================================================
USE olist_ecommerce;

-- spend: orders and total spend per real customer (delivered orders only)
-- deciles: NTILE(10) splits customers by spend. spend_decile 1 = the top 10% of spenders
CREATE OR REPLACE VIEW vw_dim_customer AS
WITH spend AS (
    SELECT c.customer_unique_id,
           COUNT(DISTINCT o.order_id) AS frequency,
           ROUND(SUM(oi.price), 2) AS monetary
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
deciles AS (
    SELECT customer_unique_id, frequency, monetary,
           NTILE(10) OVER (ORDER BY monetary DESC) AS spend_decile
    FROM spend
)
SELECT r.customer_unique_id,
       r.customer_city,
       r.customer_state,
       r.customer_zip_code_prefix,
       COALESCE(rfm.segment, 'No delivered order') AS segment,
       COALESCE(rfm.segment_order, 7) AS segment_order,
       d.frequency,
       d.monetary,
       d.spend_decile
FROM (
    SELECT c.customer_unique_id, c.customer_city, c.customer_state, c.customer_zip_code_prefix,
           ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id
                              ORDER BY o.order_purchase_timestamp DESC) AS rn
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
) r
LEFT JOIN vw_customer_rfm rfm ON r.customer_unique_id = rfm.customer_unique_id
LEFT JOIN deciles d ON r.customer_unique_id = d.customer_unique_id
WHERE r.rn = 1;

-- Check 1: the row count must not change. Expected: 96,096
SELECT COUNT(*) AS dim_customers FROM vw_dim_customer;

-- Check 2: repeat customers, from the new column. Expected: 93,358 | 2,801 | 3.00
SELECT COUNT(frequency) AS customers_with_orders,
       SUM(frequency >= 2) AS repeat_customers,
       ROUND(100 * SUM(frequency >= 2) / COUNT(frequency), 2) AS repeat_pct
FROM vw_dim_customer;

-- Check 3: the revenue by spend decile must match Phase 4 (file 14)
-- Expected decile 1: 9,336 customers | 5,434,024.58 | 41.1%
SELECT spend_decile,
       COUNT(*) AS customers,
       ROUND(SUM(monetary), 2) AS revenue,
       ROUND(100 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS revenue_pct
FROM vw_dim_customer
WHERE spend_decile IS NOT NULL
GROUP BY spend_decile
ORDER BY spend_decile;