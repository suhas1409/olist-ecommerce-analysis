-- =====================================================================
-- FILE:    16_views_dimensions.sql
-- PHASE:   5 - Prepare data for Power BI
-- PURPOSE: The dimension tables of the star schema: customer, product, seller.
-- NOTE:    CREATE OR REPLACE VIEW can be re-run safely.
-- =====================================================================
USE olist_ecommerce;

-- ---------- Customer dimension: one row per REAL person ----------
-- A person can have several customer_id values (one per order), and the city may differ.
-- ROW_NUMBER() ranks each person's orders newest first; rn = 1 keeps the latest location.
CREATE OR REPLACE VIEW vw_dim_customer AS
SELECT customer_unique_id, customer_city, customer_state
FROM (
    SELECT c.customer_unique_id, c.customer_city, c.customer_state,
           ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id
                              ORDER BY o.order_purchase_timestamp DESC) AS rn
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
) ranked
WHERE rn = 1;

-- ---------- Product dimension: one row per product ----------
-- COALESCE: products without a category (610) show as 'unknown' instead of blank
CREATE OR REPLACE VIEW vw_dim_product AS
SELECT p.product_id,
       COALESCE(t.product_category_name_english, 'unknown') AS category
FROM products p
LEFT JOIN category_translation t
       ON p.product_category_name = t.product_category_name;

-- ---------- Seller dimension: one row per seller ----------
CREATE OR REPLACE VIEW vw_dim_seller AS
SELECT seller_id, seller_city, seller_state
FROM sellers;

-- ---------- Check 1: row counts. Expected: customers = unique_ids in customers table,
--            products = 32,951, sellers = 3,095
SELECT (SELECT COUNT(*) FROM vw_dim_customer) AS dim_customers,
       (SELECT COUNT(DISTINCT customer_unique_id) FROM customers) AS unique_ids_in_customers,
       (SELECT COUNT(*) FROM vw_dim_product) AS dim_products,
       (SELECT COUNT(*) FROM vw_dim_seller) AS dim_sellers;

-- ---------- Check 2: does every fact row find its dimension row? Expected: 0, 0, 0
-- A non-zero value would make rows disappear (or show blank) in Power BI.
SELECT (SELECT COUNT(*) FROM vw_fact_sales f
        LEFT JOIN vw_dim_customer d ON f.customer_unique_id = d.customer_unique_id
        WHERE d.customer_unique_id IS NULL) AS missing_customers,
       (SELECT COUNT(*) FROM vw_fact_sales f
        LEFT JOIN vw_dim_product d ON f.product_id = d.product_id
        WHERE d.product_id IS NULL) AS missing_products,
       (SELECT COUNT(*) FROM vw_fact_sales f
        LEFT JOIN vw_dim_seller d ON f.seller_id = d.seller_id
        WHERE d.seller_id IS NULL) AS missing_sellers;