-- =====================================================================
-- FILE:    12_rfm_segments.sql
-- PHASE:   4 - Answer the business question
-- PURPOSE: Group customers into segments by Recency, Frequency and Monetary value.
-- =====================================================================
USE olist_ecommerce;

-- CTE 1 (customer): one row per real person with their three RFM measures
--   recency_days: days between their last order and the newest order in the data
--   frequency:    number of delivered orders
--   monetary:     total item price spent
-- CTE 2 (scored): NTILE(5) splits customers into 5 equal groups (5 = best)
--   r_score: 5 = bought most recently. m_score: 5 = spent the most.
--   f_score is only 1 or 2, because 97% of customers have exactly one order,
--   so splitting frequency into 5 groups would be meaningless.
WITH customer As(
	SELECT c.customer_unique_id,
		DATEDIFF((SELECT MAX(order_purchase_timestamp) FROM orders),
		MAX(o.order_purchase_timestamp)) AS recency_days,
		COUNT(DISTINCT o.order_id) AS frequency,
		SUM(oi.price) AS monetary
	FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
scored AS(
	SELECT customer.*,
		NTILE(5) OVER (ORDER BY recency_days DESC) as r_score,
        NTILE(5) OVER (ORDER BY monetary) AS m_score
	FROM customer
)
SELECT CASE
		WHEN frequency >= 2 AND r_score >=3 THEN '1 Loyal (repeat, recent)'
		WHEN frequency >= 2 THEN '2 Repeat, lapsing'
		WHEN m_score >= 4 AND r_score >= 4 THEN '3 New big spenders'
		WHEN m_score >= 4 THEN '4 Lapsed big spenders'
		WHEN r_score >= 4 THEN '5 New customers'
		ELSE '6 Lapsed one-time buyers'
	END AS segment,
    COUNT(*) AS customers,
    ROUND(SUM(monetary), 2) AS revenue,
    ROUND(100 * SUM(monetary) / SUM(SUM(monetary)) OVER(), 1) AS revenue_pct,
    ROUND(AVG(monetary), 2)
FROM scored
GROUP BY segment
ORDER BY segment;
