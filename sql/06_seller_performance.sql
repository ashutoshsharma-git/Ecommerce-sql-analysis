-- =========================================================
-- BUSINESS KPI DASHBOARD QUERIES
-- =========================================================
-- Objective:
-- Build business KPIs covering revenue,
-- payments, products, geography, and reviews.
-- =========================================================


-- =========================================================
-- 1. Seller Revenue & Review Analysis
-- =========================================================

SELECT
    oi.seller_id,
    p.product_category_name AS category,
    r.review_score,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN order_reviews r
    ON oi.order_id = r.order_id
GROUP BY oi.seller_id, category, r.review_score
ORDER BY total_revenue DESC
LIMIT 50;


-- =========================================================
-- 2. Payment Failure Analysis
-- =========================================================

SELECT
    op.payment_type,
    COUNT(*) AS total_payments,
    SUM(
        CASE
            WHEN o.order_status IN ('canceled', 'unavailable')
            THEN 1
            ELSE 0
        END
    ) AS failed_transactions,
    CONCAT(
        ROUND(
            (
                SUM(
                    CASE
                        WHEN o.order_status IN ('canceled', 'unavailable')
                        THEN 1
                        ELSE 0
                    END
                ) * 100.0
            ) / COUNT(*),
            2
        ),
        '%'
    ) AS payment_failure_rate
FROM order_payments op
LEFT JOIN orders o
    ON op.order_id = o.order_id
GROUP BY op.payment_type
ORDER BY payment_failure_rate DESC;


-- =========================================================
-- 3. Geographic Performance Analysis
-- =========================================================

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS average_order_value,
    ROUND(
        AVG(
            DATEDIFF(
                o.order_delivered_customer_date,
                o.order_purchase_timestamp
            )
        ),
        2
    ) AS average_delivery_days,
    ROUND(AVG(r.review_score), 2) AS average_review_rating
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
LEFT JOIN order_reviews r
    ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_revenue DESC;


-- =========================================================
-- 4. Product Category Performance Dashboard
-- =========================================================

SELECT
    p.product_category_name AS category,
    COUNT(DISTINCT p.product_id) AS total_products,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS average_item_price,
    ROUND(AVG(r.review_score), 2) AS average_review_rating
FROM products p
LEFT JOIN order_items oi
    ON p.product_id = oi.product_id
LEFT JOIN order_reviews r
    ON oi.order_id = r.order_id
GROUP BY category
ORDER BY total_revenue DESC
LIMIT 10;

 

-- =========================================================
-- 5. Payment Failure Rate Analysis
-- Business Problem:
-- Analyze cancellation and failed order trends
-- across different payment methods.
-- =========================================================

WITH payment_status_summary AS (
    SELECT
        p.payment_type,

        SUM(
            CASE
                WHEN o.order_status = 'delivered'
                THEN 1
                ELSE 0
            END
        ) AS delivered_orders,

        SUM(
            CASE
                WHEN o.order_status = 'unavailable'
                THEN 1
                ELSE 0
            END
        ) AS unavailable_orders,

        SUM(
            CASE
                WHEN o.order_status = 'canceled'
                THEN 1
                ELSE 0
            END
        ) AS canceled_orders,

        COUNT(o.order_status) AS total_orders

    FROM order_payments p
    LEFT JOIN orders o
        ON p.order_id = o.order_id

    GROUP BY p.payment_type
)

SELECT
    payment_type,
    delivered_orders,
    unavailable_orders,
    canceled_orders,
    total_orders,

    CONCAT(
        ROUND(
            (canceled_orders * 100.0 / total_orders),
            2
        ),
        '%'
    ) AS cancellation_rate

FROM payment_status_summary
ORDER BY cancellation_rate DESC;