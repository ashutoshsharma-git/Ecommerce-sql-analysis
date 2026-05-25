-- =========================================================
-- CUSTOMER & SELLER PERFORMANCE ANALYSIS
-- =========================================================
-- Objective:
-- Analyze customer value, seller quality,
-- order health, and product performance.
-- =========================================================


-- =========================================================
-- 1. Customer Segmentation Analysis
-- =========================================================

WITH customer_metrics AS (
    SELECT
        o.customer_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS total_customer_spend,
        AVG(oi.price) AS average_order_value
    FROM orders o
    LEFT JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY o.customer_id
)

SELECT
    customer_id,
    total_orders,
    ROUND(total_customer_spend, 2) AS total_customer_spend,
    ROUND(average_order_value, 2) AS average_order_value,
    CASE
        WHEN total_customer_spend > 1000 THEN 'VIP Customer'
        WHEN total_customer_spend BETWEEN 500 AND 1000 THEN 'Regular Customer'
        ELSE 'Casual Customer'
    END AS customer_segment
FROM customer_metrics
ORDER BY total_customer_spend DESC;


-- =========================================================
-- 2. At-Risk Sellers Analysis
-- =========================================================

WITH seller_review_metrics AS (
    SELECT
        s.seller_id,
        COUNT(DISTINCT o.order_id) AS recent_orders,
        COUNT(
            CASE
                WHEN r.review_score = 5 THEN 1
            END
        ) AS five_star_reviews
    FROM sellers s
    LEFT JOIN order_items oi
        ON s.seller_id = oi.seller_id
    LEFT JOIN orders o
        ON oi.order_id = o.order_id
    LEFT JOIN order_reviews r
        ON o.order_id = r.order_id
    WHERE o.order_purchase_timestamp >= DATE_SUB(NOW(), INTERVAL 90 DAY)
    GROUP BY s.seller_id
)

SELECT
    seller_id,
    recent_orders,
    five_star_reviews
FROM seller_review_metrics
WHERE five_star_reviews = 0
    AND recent_orders > 0;


-- =========================================================
-- 3. Order Health Monitoring
-- =========================================================

SELECT
    o.order_id,
    o.order_status,
    DATEDIFF(
        o.order_delivered_customer_date,
        o.order_purchase_timestamp
    ) AS delivery_days,
    r.review_score,
    CASE
        WHEN DATEDIFF(
            o.order_delivered_customer_date,
            o.order_purchase_timestamp
        ) > 10 THEN 'Late Delivery'

        WHEN r.review_score < 3 THEN 'Low Customer Rating'

        WHEN o.order_status IN ('canceled', 'unavailable')
            THEN 'Order Failure'

        ELSE 'Healthy Order'
    END AS order_health_status
FROM orders o
LEFT JOIN order_reviews r
    ON o.order_id = r.order_id
WHERE DATEDIFF(
        o.order_delivered_customer_date,
        o.order_purchase_timestamp
    ) > 10
    OR r.review_score < 3
    OR o.order_status IN ('canceled', 'unavailable');


-- =========================================================
-- 4. Low-Performing Products Analysis
-- =========================================================

SELECT
    p.product_id,
    p.product_category_name,
    COUNT(DISTINCT oi.order_id) AS total_sales,
    ROUND(AVG(r.review_score), 2) AS average_rating,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM products p
LEFT JOIN order_items oi
    ON p.product_id = oi.product_id
LEFT JOIN order_reviews r
    ON oi.order_id = r.order_id
GROUP BY p.product_id, p.product_category_name
HAVING total_sales < 50
    AND average_rating < 3
ORDER BY total_revenue ASC;


-- =========================================================
-- 5. Customer Lifetime Value Analysis
-- =========================================================

SELECT
    o.customer_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS customer_lifetime_value,
    ROUND(AVG(oi.price), 2) AS average_order_value,
    COUNT(oi.product_id) AS total_items_purchased
FROM orders o
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY o.customer_id
ORDER BY customer_lifetime_value DESC
LIMIT 100;