 -- =========================================================
-- CUSTOMER RETENTION & CHURN ANALYSIS
-- =========================================================
-- Objective:
-- Identify customer engagement patterns,
-- repeat purchase behavior, and churn risk.
-- =========================================================


-- =========================================================
-- 1. Customer Retention Segmentation
-- =========================================================

WITH customer_activity AS (
    SELECT
        o.customer_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        ROUND(AVG(r.review_score), 2) AS average_review_rating,
        SUM(
            CASE
                WHEN r.review_comment IS NOT NULL
                THEN 1
                ELSE 0
            END
        ) AS reviews_with_comments,
        DATEDIFF(
            NOW(),
            MAX(o.order_purchase_timestamp)
        ) AS inactive_days
    FROM orders o
    LEFT JOIN order_reviews r
        ON o.order_id = r.order_id
    GROUP BY o.customer_id
)

SELECT
    CASE
        WHEN total_orders >= 3 THEN 'Loyal Customers'
        WHEN total_orders = 2 THEN 'Repeat Customers'
        ELSE 'One-Time Customers'
    END AS customer_segment,
    COUNT(*) AS total_customers,
    ROUND(AVG(average_review_rating), 2) AS average_customer_satisfaction,
    ROUND(AVG(inactive_days), 0) AS average_inactive_days
FROM customer_activity
GROUP BY customer_segment
ORDER BY total_customers DESC;


-- =========================================================
-- 2. Customer Churn Risk Analysis
-- =========================================================

SELECT
    o.customer_id,
    MAX(o.order_purchase_timestamp) AS last_order_date,
    DATEDIFF(
        NOW(),
        MAX(o.order_purchase_timestamp)
    ) AS days_since_last_order,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(AVG(r.review_score), 2) AS average_review_rating,

    CASE
        WHEN DATEDIFF(
            NOW(),
            MAX(o.order_purchase_timestamp)
        ) > 365
            THEN 'High Churn Risk'

        WHEN DATEDIFF(
            NOW(),
            MAX(o.order_purchase_timestamp)
        ) > 180
            THEN 'Medium Churn Risk'

        WHEN DATEDIFF(
            NOW(),
            MAX(o.order_purchase_timestamp)
        ) > 90
            THEN 'Low Churn Risk'

        ELSE 'Active Customers'
    END AS churn_risk_segment

FROM orders o
LEFT JOIN order_reviews r
    ON o.order_id = r.order_id
GROUP BY o.customer_id
HAVING days_since_last_order > 90
ORDER BY days_since_last_order DESC;