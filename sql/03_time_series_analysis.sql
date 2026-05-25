-- =========================================================
-- TIME SERIES & DELIVERY ANALYSIS
-- =========================================================
-- Objective:
-- Analyze monthly order growth, delivery efficiency,
-- and operational trends over time.
-- =========================================================


-- =========================================================
-- 1. Average Delivery Time by State
-- =========================================================

SELECT
    c.customer_state,
    ROUND(
        AVG(
            DATEDIFF(
                o.order_delivered_customer_date,
                o.order_purchase_timestamp
            )
        ),
        0
    ) AS average_delivery_days,
    COUNT(*) AS delivered_orders
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY average_delivery_days DESC;


-- =========================================================
-- 2. Monthly Order Volume Trend
-- =========================================================

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(*) AS monthly_order_volume
FROM orders o
GROUP BY order_month
ORDER BY order_month;


-- =========================================================
-- 3. Month-over-Month Order Growth
-- =========================================================

WITH monthly_orders AS (
    SELECT
        DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
        COUNT(*) AS monthly_orders
    FROM orders
    GROUP BY order_month
)

SELECT
    order_month,
    monthly_orders,
    LAG(monthly_orders) OVER(
        ORDER BY order_month
    ) AS previous_month_orders,
    CONCAT(
        ROUND(
            (
                (monthly_orders - LAG(monthly_orders) OVER(ORDER BY order_month))
                /
                LAG(monthly_orders) OVER(ORDER BY order_month)
            ) * 100,
            1
        ),
        '%'
    ) AS mom_growth_rate
FROM monthly_orders
ORDER BY order_month;


-- =========================================================
-- 4. Yearly Delivery Performance Trend
-- =========================================================

SELECT
    YEAR(o.order_purchase_timestamp) AS order_year,
    COUNT(o.order_id) AS total_orders,
    CONCAT(
        ROUND(
            AVG(
                DATEDIFF(
                    o.order_delivered_customer_date,
                    o.order_purchase_timestamp
                )
            )
        ),
        ' days'
    ) AS average_delivery_time
FROM orders o
WHERE o.order_status = 'delivered'
GROUP BY order_year
ORDER BY order_year;