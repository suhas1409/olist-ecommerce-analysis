-- =====================================================================
-- FILE:    02_types_and_indexes.sql
-- PHASE:   2 - Make joins fast
-- PURPOSE: MySQL cannot index a TEXT column, so first change each ID column to
--          VARCHAR(50), then index every column used in joins. Without indexes,
--          joining 100K+ rows is slow.
-- STATUS:  DONE (15 indexes)
-- WARNING: Run once. A second run gives "Duplicate key name" (harmless).
-- =====================================================================
USE olist_ecommerce;

-- products: join key for order_items
ALTER TABLE products MODIFY product_id VARCHAR(50);
CREATE INDEX idx_products_id ON products(product_id);

-- order_items: joins to orders, products and sellers
ALTER TABLE order_items MODIFY order_id VARCHAR(50), MODIFY product_id VARCHAR(50), MODIFY seller_id VARCHAR(50);
CREATE INDEX idx_items_order ON order_items(order_id);
CREATE INDEX idx_items_product ON order_items(product_id);
CREATE INDEX idx_items_seller ON order_items(seller_id);

-- orders: joins to order_items and customers
ALTER TABLE orders MODIFY order_id VARCHAR(50), MODIFY customer_id VARCHAR(50);
CREATE INDEX idx_orders_id ON orders(order_id);
CREATE INDEX idx_orders_customer ON orders(customer_id);

-- customers: customer_unique_id identifies the real person (needed for repeat-customer analysis)
ALTER TABLE customers MODIFY customer_id VARCHAR(50), MODIFY customer_unique_id VARCHAR(50);
CREATE INDEX idx_cust_id ON customers(customer_id);
CREATE INDEX idx_cust_unique ON customers(customer_unique_id);

-- payments and reviews: both join back to orders
ALTER TABLE order_payments MODIFY order_id VARCHAR(50);
CREATE INDEX idx_pay_order ON order_payments(order_id);
CREATE INDEX idx_reviews_order ON order_reviews(order_id);

-- geolocation: join by zip prefix (used later for the map)
CREATE INDEX idx_geo_zip ON geolocation(geolocation_zip_code_prefix);

-- sellers: was missed in the first pass
ALTER TABLE sellers MODIFY seller_id VARCHAR(50);
CREATE INDEX idx_sellers_id ON sellers(seller_id);

-- Category columns: used to join products to category_translation
ALTER TABLE category_translation MODIFY product_category_name VARCHAR(100);   -- see file 03 if this errors
ALTER TABLE products MODIFY product_category_name VARCHAR(100);
CREATE INDEX idx_products_cat ON products(product_category_name);
CREATE INDEX idx_trans_cat ON category_translation(product_category_name);

-- Check: lists every index created by this file. Expected: 15 rows.
SELECT table_name, index_name
FROM information_schema.statistics
WHERE table_schema = DATABASE() AND index_name LIKE 'idx_%'
ORDER BY table_name;
