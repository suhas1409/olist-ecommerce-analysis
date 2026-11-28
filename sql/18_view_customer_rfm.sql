-- =====================================================================
-- FILE:    18_view_customer_rfm.sql
-- PHASE:   5 - Prepare data for Power BI
-- PURPOSE: One row per customer with their RFM scores and segment name,
--          so Power BI can slice any chart by segment.
-- NOTE:    Same logic as 12_rfm_segments.sql. The thresholds are relative to this data.
-- =====================================================================
USE olist_ecommerce;

-- customer: recency, frequency and monetary value per real person (delivered orders only)
-- scored:   NTILE(5) groups; r_score 5 = most recent buyers, m_score 5 = biggest spenders
-- segment_order: a number 1 to 6, so Power BI can sort the segments in a sensible order
-- ELT(n, ...): returns the n-th text in the list, which turns the number into a name
CREATE OR REPLACE VIEW vw_customer_rfm AS
WITH customer AS (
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
scored AS (
    SELECT customer.*,
           NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
           NTILE(5) OVER (ORDER BY monetary) AS m_score
    FROM customer
)
SELECT s.*,
       ELT(s.segment_order,
           'Loyal (repeat, recent)', 'Repeat, lapsing', 'New big spenders',
           'Lapsed big spenders', 'New customers', 'Lapsed one-time buyers') AS segment
FROM (
    SELECT scored.*,
           CASE WHEN frequency >= 2 AND r_score >= 3 THEN 1
                WHEN frequency >= 2 THEN 2
                WHEN m_score >= 4 AND r_score >= 4 THEN 3
                WHEN m_score >= 4 THEN 4
                WHEN r_score >= 4 THEN 5
                ELSE 6 END AS segment_order
    FROM scored
) s;

-- Check: must match the Phase 4 result exactly
-- Expected customers: 1,805 | 996 | 14,471 | 20,735 | 21,669 | 33,682 (total 93,358)
SELECT segment_order, segment,
       COUNT(*) AS customers,
       ROUND(SUM(monetary), 2) AS revenue
FROM vw_customer_rfm
GROUP BY segment_order, segment
ORDER BY segment_order;