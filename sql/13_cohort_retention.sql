-- =====================================================================
-- FILE:    13_cohort_retention.sql
-- PHASE:   4 - Answer the business question
-- PURPOSE: Of the customers who first bought in a given month, how many
--          bought again 1, 3 and 6 months later?
-- NOTE:    Cohorts run from Jan 2017 to Feb 2018 only. Earlier months are too small,
--          and later ones have not had 6 months of data (delivered orders end Aug 2018).
-- =====================================================================
USE olist_ecommerce;

-- CTE 1 (first_order): each real person's first order month = their cohort
-- CTE 2 (activity):    every month in which each person ordered (DISTINCT avoids duplicates)
-- CTE 3 (cohort_activity): joins the two and measures m = months since the first order
--   TIMESTAMPDIFF(MONTH, a, b) gives whole months between two dates
WITH first_order AS (
    SELECT c.customer_unique_id,
           DATE_FORMAT(MIN(o.order_purchase_timestamp), '%Y-%m-01') AS cohort_month
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
activity AS (
    SELECT DISTINCT c.customer_unique_id,
           DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01') AS order_month
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
),
cohort_activity AS (
    SELECT f.cohort_month,
           a.customer_unique_id,
           TIMESTAMPDIFF(MONTH, f.cohort_month, a.order_month) AS m
    FROM first_order f
    JOIN activity a ON f.customer_unique_id = a.customer_unique_id
)
-- Conditional counting: COUNT(DISTINCT CASE WHEN m = 3 THEN id END) counts customers
-- active exactly 3 months after their first order. m = 0 is the cohort size itself.
SELECT cohort_month,
       COUNT(DISTINCT CASE WHEN m = 0 THEN customer_unique_id END) AS cohort_size,
       COUNT(DISTINCT CASE WHEN m = 1 THEN customer_unique_id END) AS month_1,
       COUNT(DISTINCT CASE WHEN m = 3 THEN customer_unique_id END) AS month_3,
       COUNT(DISTINCT CASE WHEN m = 6 THEN customer_unique_id END) AS month_6,
       ROUND(100 * COUNT(DISTINCT CASE WHEN m = 1 THEN customer_unique_id END)
                 / COUNT(DISTINCT CASE WHEN m = 0 THEN customer_unique_id END), 2) AS m1_pct,
       ROUND(100 * COUNT(DISTINCT CASE WHEN m = 3 THEN customer_unique_id END)
                 / COUNT(DISTINCT CASE WHEN m = 0 THEN customer_unique_id END), 2) AS m3_pct,
       ROUND(100 * COUNT(DISTINCT CASE WHEN m = 6 THEN customer_unique_id END)
                 / COUNT(DISTINCT CASE WHEN m = 0 THEN customer_unique_id END), 2) AS m6_pct
FROM cohort_activity
WHERE cohort_month BETWEEN '2017-01-01' AND '2018-02-01'
GROUP BY cohort_month
ORDER BY cohort_month; 