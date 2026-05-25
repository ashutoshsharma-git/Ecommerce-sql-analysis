-- =========================================================
-- REVENUE & PAYMENT ANALYSIS
-- =========================================================
-- Objective:
-- Analyze revenue trends, payment behavior,
-- customer retention, and seller pricing strategy.
-- =========================================================


-- =========================================================
-- 1. Revenue by Product Category
-- =========================================================

SELECT
    p.product_category_name AS category,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY total_revenue DESC;


-- =========================================================
-- 2. Monthly Average Order Value Analysis
-- =========================================================

WITH monthly_order_metrics AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        COUNT(DISTINCT o.order_id) AS total_orders,
        ROUND(AVG(oi.price), 2) AS average_item_price
    FROM orders o
    LEFT JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY order_month
)

SELECT *
FROM monthly_order_metrics
WHERE average_item_price = (
        SELECT MAX(average_item_price)
        FROM monthly_order_metrics
    )
   OR average_item_price = (
        SELECT MIN(average_item_price)
        FROM monthly_order_metrics
    )
ORDER BY order_month;


-- =========================================================
-- 3. Premium Sellers Analysis
-- =========================================================

SELECT
    seller_id,
    ROUND(AVG(price), 2) AS average_product_price,
    COUNT(*) AS total_products_sold
FROM order_items
GROUP BY seller_id
HAVING AVG(price) > 500
ORDER BY average_product_price DESC;


-- =========================================================
-- 4. Payment Method Performance Analysis
-- =========================================================

SELECT
    op.payment_type,
    COUNT(*) AS total_transactions,
    ROUND(AVG(op.payment_installments), 2) AS average_installments,
    ROUND(AVG(op.payment_value), 2) AS average_transaction_value,
    ROUND(SUM(op.payment_value), 2) AS total_payment_revenue
FROM order_payments op
GROUP BY op.payment_type
ORDER BY total_payment_revenue DESC;


-- =========================================================
-- 5. Repeat Customer Rate
-- KPI:
-- Measures customer retention percentage.
-- =========================================================

WITH customer_order_summary AS (
    SELECT
        customer_id,
        COUNT(*) AS total_orders
    FROM orders
    GROUP BY customer_id
),

customer_stats AS (
    SELECT
        COUNT(*) AS total_customers,
        COUNT(
            CASE
                WHEN total_orders >= 2 THEN 1
            END
        ) AS repeat_customers
    FROM customer_order_summary
)

SELECT
    repeat_customers,
    total_customers,
    ROUND(
        repeat_customers * 100.0 / total_customers,
        2
    ) AS repeat_customer_rate
FROM customer_stats;