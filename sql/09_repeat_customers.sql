-- =====================================================================
-- FILE:    09_repeat_customers.sql
-- PHASE:   4 - Answer the business question
-- PURPOSE: What share of customers buys more than once?
-- NOTE:    Uses customer_unique_id (the real person). customer_id changes with
--          every order, so counting it would wrongly show no repeat customers.
-- =====================================================================
USE olist_ecommerce;

-- CTE: first count delivered orders per real person
-- SUM(orders > 1): counts the people with more than one order
-- AVG(orders): average orders per person
WITH customer_orders AS (
	SELECT c.customer_unique_id,
		COUNT(DISTINCT o.order_id) AS orders
	FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT COUNT(*) AS customers,
	SUM(orders > 1) AS repeat_customers,
    ROUND(100 * SUM(orders > 1) / COUNT(*), 2) AS repeat_pct,
    ROUND(AVG(orders), 3) AS avg_orders_per_customer,
    MAX(orders) AS max_orders
FROM customer_orders;
    