-- =====================================================================
-- FILE:    11_reviews_vs_delivery.sql
-- PHASE:   4 - Answer the business question
-- PURPOSE: Do late deliveries get worse review scores, and how much of the
--          low-review problem do they cause?
-- =====================================================================
USE olist_ecommerce;

-- ---------------------------------------------------------------------
-- Part 1: review score and low-score rate, late vs on time
-- ---------------------------------------------------------------------
-- CTE: a few orders have more than one review, so average the score per order first.
--      Without this, those orders would be counted twice in the join.
-- CASE: labels each order 'late' or 'on time' by comparing delivery with the promised date
-- pct_low_scores: share of orders rated 1 or 2 out of 5
WITH order_review AS (
    SELECT order_id, AVG(review_score) AS score
    FROM order_reviews
    GROUP BY order_id
)
SELECT CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 'late' ELSE 'on time' END          AS delivery_status,
       COUNT(*)                                     AS orders,
       ROUND(AVG(r.score), 2)                       AS avg_review_score,
       ROUND(100 * SUM(r.score <= 2) / COUNT(*), 1) AS pct_low_scores
FROM orders o
JOIN order_review r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery_status;

-- Result:
-- on time | 88,163 | 4.29 | 9.2
-- late    |  7,661 | 2.57 | 54.0
-- Finding: late orders score 1.7 stars lower, and 54.0% of them get 1 or 2 stars
-- against 9.2% of on-time orders.

-- ---------------------------------------------------------------------
-- Part 2: share of all low-rated orders that were late
-- Answers: how much of the low-review problem comes from late deliveries?
-- ---------------------------------------------------------------------
-- SUM(r.score <= 2): orders rated 1 or 2 stars
-- The window SUM gives each group's share of all low-rated orders
WITH order_review AS (
    SELECT order_id, AVG(review_score) AS score
    FROM order_reviews
    GROUP BY order_id
)
SELECT CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 'late' ELSE 'on time' END AS delivery_status,
       COUNT(*)                            AS reviewed_orders,
       SUM(r.score <= 2)                   AS low_score_orders,
       ROUND(100 * SUM(r.score <= 2) / SUM(SUM(r.score <= 2)) OVER (), 1) AS share_of_low_scores
FROM orders o
JOIN order_review r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery_status;

-- Result:
-- on time | 88,163 | 8,100 | 66.2
-- late    |  7,661 | 4,136 | 33.8
-- Finding: late orders are 8.1% of orders but 33.8% of all low-rated orders.
-- Base: the 95,824 delivered orders that have both a review and a delivery date.
-- Note: this shows a strong link between late delivery and low reviews, not proof of cause.