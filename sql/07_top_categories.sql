-- =====================================================================
-- FILE:    07_top_categories.sql
-- PHASE:   4 - Answer the business question
-- PURPOSE: Which product categories bring in the most revenue?
-- =====================================================================
USE olist_ecommerce;

-- JOIN products: each item belongs to a product, and the product has the category
-- LEFT JOIN category_translation: shows the English name, and keeps products without one
-- COALESCE: the 610 uncategorised products show as 'unknown' instead of disappearing
-- SUM(SUM(price)) OVER (): the window function gives the grand total, so each
--   category's share of total revenue can be calculated in the same query
SELECT COALESCE(t.product_category_name_english, 'Unknown') AS category,
	COUNT(DISTINCT o.order_id) AS orders,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(100 * SUM(oi.price) / SUM(SUM(oi.price)) OVER(), 1) AS revenue_pct
FROM orders o 
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN category_translation t ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY revenue DESC
LIMIT 15; 