-- =====================================================================
-- FILE:    10_delivery_performance.sql
-- PHASE:   4 - Answer the business question
-- PURPOSE: How long does delivery take, and how often is it later than promised?
-- =====================================================================
USE olist_ecommerce;

-- DATEDIFF(later, earlier): days between two dates. It works now that the columns are DATETIME
-- avg_delivery_days: actual days from purchase to the customer receiving the order
-- avg_promised_days: days the customer was promised at purchase
-- late: delivered after the estimated date
-- IS NOT NULL: a few 'delivered' orders have no delivery date, so they cannot be measured
SELECT COUNT(*) AS measured_orders,
	ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp)), 1) AS avg_delivery_days,
    ROUND(AVG(DATEDIFF(order_estimated_delivery_date, order_purchase_timestamp)), 1) AS avg_promised_days,
    SUM(order_delivered_customer_date > order_estimated_delivery_date) as late_orders, 
    ROUND(100 * SUM(order_delivered_customer_date > order_estimated_delivery_date) / COUNT(*),  1) AS late_pct
FROM orders
WHERE order_status = 'delivered'
	AND order_delivered_customer_date IS NOT NULL;