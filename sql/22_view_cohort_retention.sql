-- =====================================================================
-- FILE:    22_view_cohort_retention.sql
-- PHASE:   5 - Prepare data for Power BI
-- PURPOSE: Create a reusable cohort retention view in long format.
--          Each row represents one cohort month and one month number.
--          This view supports retention charts and a future cohort matrix.
-- NOTE:    Uses the same business logic as 13_cohort_retention.sql.
--          Cohorts run from Jan 2017 to Feb 2018 only, and months 0 to 6
--          are included so each cohort has sufficient observation time.
-- =====================================================================

USE olist_ecommerce;

-- CTE 1 (first_order): identifies each real customer's first delivered
--                      purchase month. This becomes their cohort month.
--
-- CTE 2 (activity):    identifies every month in which each customer
--                      made a delivered purchase.
--                      DISTINCT prevents duplicate customer-month rows.
--
-- CTE 3 (cohort_activity):
--                      joins each customer's cohort with their activity
--                      and calculates months_since_first.
--                      TIMESTAMPDIFF(MONTH, a, b) calculates the number
--                      of whole months between the two month-start dates.

CREATE OR REPLACE VIEW vw_cohort_retention AS
WITH first_order AS (
    SELECT
        c.customer_unique_id,
        DATE_FORMAT(
            MIN(o.order_purchase_timestamp),
            '%Y-%m-01'
        ) AS cohort_month
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

activity AS (
    SELECT DISTINCT
        c.customer_unique_id,
        DATE_FORMAT(
            o.order_purchase_timestamp,
            '%Y-%m-01'
        ) AS order_month
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
),

cohort_activity AS (
    SELECT
        f.cohort_month,
        a.customer_unique_id,
        TIMESTAMPDIFF(
            MONTH,
            f.cohort_month,
            a.order_month
        ) AS months_since_first
    FROM first_order f
    JOIN activity a
        ON f.customer_unique_id = a.customer_unique_id
)

-- Final SELECT:
-- CAST converts cohort_month into a DATE data type for Power BI.
-- months_since_first identifies the customer's activity month:
--   0 = first purchase month (cohort month)
--   1 = one month after first purchase
--   2 = two months after first purchase
--   ...
--   6 = six months after first purchase
--
-- COUNT(DISTINCT customer_unique_id) counts each active customer once
-- within each cohort and month number.
--
-- WHERE limits the analysis to eligible cohorts and months.
-- GROUP BY produces one row per cohort month and month number.

SELECT
    CAST(cohort_month AS DATE) AS cohort_date,
    months_since_first,
    COUNT(DISTINCT customer_unique_id) AS active_customers
FROM cohort_activity
WHERE cohort_month BETWEEN '2017-01-01' AND '2018-02-01'
  AND months_since_first BETWEEN 0 AND 6
GROUP BY
    cohort_month,
    months_since_first;


-- =====================================================================
-- VALIDATION
-- PURPOSE: Sum active customers across all cohorts for each month number.
--          Compare these totals with the corresponding counts from
--          13_cohort_retention.sql.
-- NOTE:    This is a validation query, not part of the view definition.
-- =====================================================================

SELECT
    months_since_first,
    SUM(active_customers) AS active_customers
FROM vw_cohort_retention
GROUP BY months_since_first
ORDER BY months_since_first;