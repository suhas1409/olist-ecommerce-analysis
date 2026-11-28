-- =====================================================================
-- FILE:    19_view_dim_customer_final.sql
-- PHASE:   5 - Prepare data for Power BI
-- PURPOSE: Final customer dimension: location, zip prefix and RFM segment.
-- NOTE:    Replaces the version from 16_views_dimensions.sql. Safe to re-run.
-- =====================================================================
USE olist_ecommerce;

-- r: one row per real person, with the location from their latest order (rn = 1)
-- LEFT JOIN to the RFM view: customers with no delivered order have no segment,
--   so they get 'No delivered order' (segment_order 7) instead of a blank
CREATE OR REPLACE VIEW vw_dim_customer AS
SELECT r.customer_unique_id,
       r.customer_city,
       r.customer_state,
       r.customer_zip_code_prefix,
       COALESCE(rfm.segment, 'No delivered order') AS segment,
       COALESCE(rfm.segment_order, 7) AS segment_order
FROM (
    SELECT c.customer_unique_id, c.customer_city, c.customer_state, c.customer_zip_code_prefix,
           ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id
                              ORDER BY o.order_purchase_timestamp DESC) AS rn
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
) r
LEFT JOIN vw_customer_rfm rfm ON r.customer_unique_id = rfm.customer_unique_id
WHERE r.rn = 1;

-- Check 1: expected dim_customers = 96,096 (unchanged) and no_delivered_order = 2,738
-- (96,096 total customers minus the 93,358 with a delivered order)
SELECT COUNT(*) AS dim_customers,
       SUM(segment = 'No delivered order') AS no_delivered_order
FROM vw_dim_customer;

-- Check 2: customers whose zip prefix has no match in geo_clean.
-- Expected: a small number, a few hundred at most
SELECT COUNT(*) AS customers_without_geo
FROM vw_dim_customer d
LEFT JOIN geo_clean g ON d.customer_zip_code_prefix = g.zip_prefix
WHERE g.zip_prefix IS NULL;