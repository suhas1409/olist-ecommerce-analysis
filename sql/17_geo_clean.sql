-- =====================================================================
-- FILE:    17_geo_clean.sql
-- PHASE:   5 - Prepare data for Power BI
-- PURPOSE: Reduce 1M geolocation rows to one row per zip prefix for map visuals.
-- NOTE:    A table, not a view: grouping 1M rows each time Power BI refreshes would be slow.
-- =====================================================================
USE olist_ecommerce;

-- AVG(lat), AVG(lng): the centre point of all coordinates recorded for that zip prefix
-- MIN(city), MIN(state): one consistent value per prefix
DROP TABLE IF EXISTS geo_clean;
CREATE TABLE geo_clean AS
SELECT geolocation_zip_code_prefix AS zip_prefix,
       AVG(geolocation_lat) AS lat,
       AVG(geolocation_lng) AS lng,
       MIN(geolocation_city) AS city,
       MIN(geolocation_state) AS state
FROM geolocation
GROUP BY geolocation_zip_code_prefix;

-- Index for fast joins to customers
CREATE INDEX idx_geo_clean_zip ON geo_clean(zip_prefix);

-- Check 1: row count. Expected: about 19,000 (one row per zip prefix)
SELECT COUNT(*) AS zip_prefixes FROM geo_clean;

-- Check 2: customers whose zip prefix is not in geo_clean. Expected: a small number
-- (a few hundred at most). These customers would not appear on a zip-level map.
SELECT COUNT(*) AS customers_without_geo
FROM customers c
LEFT JOIN geo_clean g ON c.customer_zip_code_prefix = g.zip_prefix
WHERE g.zip_prefix IS NULL;