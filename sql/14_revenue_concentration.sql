-- =====================================================================
-- FILE:    14_revenue_concentration.sql
-- PHASE:   4 - Answer the business question
-- PURPOSE: What share of revenue comes from the top 10%, 20%, ... of customers?
-- =====================================================================
USE olist_ecommerce;

-- CTE 1 (customer_spend): total spend per real person
-- CTE 2 (ranked): NTILE(10) splits customers into 10 equal groups by spend.
--   decile 1 = the top 10% of spenders, decile 10 = the lowest 10%
WITH customer_spend AS (
    SELECT c.customer_unique_id,
           SUM(oi.price) AS spend
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
ranked AS (
    SELECT customer_unique_id, spend,
           NTILE(10) OVER (ORDER BY spend DESC) AS decile
    FROM customer_spend
)
-- revenue_pct: this decile's share of all revenue
-- cumulative_pct: running total, so the row for decile 2 is the top 20% of customers
SELECT decile,
       COUNT(*) AS customers,
       ROUND(SUM(spend), 2) AS revenue,
       ROUND(100 * SUM(spend) / SUM(SUM(spend)) OVER (), 1) AS revenue_pct,
       ROUND(100 * SUM(SUM(spend)) OVER (ORDER BY decile)
                 / SUM(SUM(spend)) OVER (), 1) AS cumulative_pct
FROM ranked
GROUP BY decile
ORDER BY decile;