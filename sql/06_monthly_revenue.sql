-- =====================================================================
-- FILE:    06_monthly_revenue.sql
-- PHASE:   4 - Answer the business question
-- PURPOSE: How do orders and revenue change month by month?
-- DEFINITION: revenue = SUM(price) of delivered orders (freight not included)
-- =====================================================================
USE olist_ecommerce;

-- JOIN: revenue lives in order_items, so each order is linked to its items
-- WHERE: keep delivered orders only (97% of orders)
-- DATE_FORMAT: rounds each date down to the first of its month, so a month groups together
-- COUNT(DISTINCT): an order with several items is counted once
SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01') AS month,
	COUNT(DISTINCT o.order_id) AS orders,
    ROUND(SUM(oi.price), 1) AS revenue
FROM orders o 
JOIN order_items oi ON o.order_id = oi.order_id
where o.order_status = 'delivered'
GROUP BY month
ORDER BY month;