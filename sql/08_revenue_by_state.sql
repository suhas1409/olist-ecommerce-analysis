-- =====================================================================
-- FILE:    08_revenue_by_state.sql
-- PHASE:   4 - Answer the business question
-- PURPOSE: Which Brazilian states bring in the most revenue and orders?
-- =====================================================================
USE olist_ecommerce;

-- JOIN customers: the state lives on the customer, linked through customer_id
-- COUNT(DISTINCT customer_unique_id): real people, not one id per order
-- revenue_pct: each state's share of total revenue (window function)
-- avg_order_value: revenue divided by orders, to compare spending per order
SELECT c.customer_state,
	COUNT(DISTINCT o.order_id) AS orders,
    COUNT(DISTINCT c.customer_unique_id) AS customers,
    ROUND(SUM(oi.price), 2) AS revenue,
    ROUND(100 * SUM(oi.price) / SUM(SUM(oi.price)) OVER(), 1) AS revenue_pct,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY revenue DESC
LIMIT 10;