-- =====================================================================
-- FILE:    01_load_data.sql
-- PHASE:   1 - Set up and load
-- PURPOSE: Load the three files that failed in the Workbench import wizard.
--          LOAD DATA is far faster and handles blanks and quotes correctly.
-- STATUS:  DONE (products 32,951 | order_reviews 99,224 | geolocation 1,000,163)
-- WARNING: Do NOT run again. The TRUNCATE / DROP lines are commented out on
--          purpose, because they delete data that is already loaded.
-- NEEDS:   Server: SET GLOBAL local_infile = 1;
--          Client: Workbench connection > Advanced > Others > OPT_LOCAL_INFILE=1
-- =====================================================================
USE olist_ecommerce;

-- Allow LOAD DATA LOCAL on the server (needs an admin account). Expected value: ON
SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;

-- ---------- PRODUCTS ----------
-- Blank cells become NULL (NULLIF). The column list follows the CSV order,
-- which differs from the table's column order.
-- TRUNCATE products;   -- only if you need to reload
-- IMPORTANT: Replace C:/path/to/data/ with your own Olist CSV folder path
-- before running this script.
LOAD DATA LOCAL INFILE 'C:/path/to/data/olist_products_dataset.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id, @cat, @name_len, @desc_len, @photos, @weight, @len, @height, @width)
SET product_category_name = NULLIF(@cat, ''),
    product_name_lenght = NULLIF(@name_len, ''),
    product_description_lenght = NULLIF(@desc_len, ''),
    product_photos_qty = NULLIF(@photos, ''),
    product_weight_g = NULLIF(@weight, ''),
    product_length_cm = NULLIF(@len, ''),
    product_height_cm = NULLIF(@height, ''),
    product_width_cm = NULLIF(@width, '');
SELECT COUNT(*) FROM products;   -- 32,951

-- ---------- ORDER_REVIEWS ----------
-- Comments contain commas and line breaks, so the quoting options matter.
-- review_id has duplicates in this dataset, so there is no primary key.
-- DROP TABLE IF EXISTS order_reviews;   -- only if you need to rebuild
CREATE TABLE order_reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME
);
LOAD DATA LOCAL INFILE 'C:/path/to/data/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(review_id, order_id, review_score, @title, @message, review_creation_date, review_answer_timestamp)
SET review_comment_title   = NULLIF(@title, ''),
    review_comment_message = NULLIF(@message, '');

SELECT COUNT(*) FROM order_reviews;   -- 99,224

-- ---------- GEOLOCATION ----------
-- 1M rows. The wizard took 2-3 hours and never finished; LOAD DATA takes seconds.
CREATE TABLE geolocation (
    geolocation_zip_code_prefix VARCHAR(10),
    geolocation_lat DECIMAL(18,15),
    geolocation_lng DECIMAL(18,15),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(5)
);
LOAD DATA LOCAL INFILE 'C:/path/to/data/olist_geolocation_dataset.csv'
INTO TABLE geolocation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;
SELECT COUNT(*) FROM geolocation;   -- 1,000,163
