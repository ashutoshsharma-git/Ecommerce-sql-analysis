-- =========================================================
-- ADVANCED SQL ANALYSIS USING WINDOW FUNCTIONS
-- =========================================================
-- Skills Used:
-- ROW_NUMBER, LAG, PARTITION BY,
-- Running Totals, Ranking Functions
-- =========================================================


-- =========================================================
-- 1. Top 3 Revenue-Generating Products per Category
-- =========================================================

WITH product_revenue AS (
    SELECT
        p.product_category_name AS category,
        p.product_id,
        ROUND(SUM(oi.price), 2) AS total_revenue
    FROM products p
    LEFT JOIN order_items oi
        ON p.product_id = oi.product_id
    GROUP BY category, p.product_id
),

ranked_products AS (
    SELECT
        category,
        product_id,
        total_revenue,
        ROW_NUMBER() OVER(
            PARTITION BY category
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM product_revenue
)

SELECT *
FROM ranked_products
WHERE revenue_rank <= 3
ORDER BY category, revenue_rank;


-- =========================================================
-- 2. Running Total of Monthly Orders
-- =========================================================

WITH monthly_orders AS (
    SELECT
        DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
        COUNT(*) AS monthly_order_count
    FROM orders
    GROUP BY order_month
)

SELECT
    order_month,
    monthly_order_count,
    SUM(monthly_order_count) OVER(
        ORDER BY order_month
    ) AS cumulative_orders
FROM monthly_orders
ORDER BY order_month;


-- =========================================================
-- 3. Average Days Between First & Second Purchase
-- =========================================================

WITH customer_orders AS (
    SELECT
        customer_id,
        order_purchase_timestamp,
        ROW_NUMBER() OVER(
            PARTITION BY customer_id
            ORDER BY order_purchase_timestamp
        ) AS order_sequence
    FROM orders
)

SELECT
    ROUND(
        AVG(
            DATEDIFF(second_order_date, first_order_date)
        )
    ) AS average_days_between_orders
FROM (
    SELECT
        customer_id,
        MAX(
            CASE
                WHEN order_sequence = 1
                THEN order_purchase_timestamp
            END
        ) AS first_order_date,
        MAX(
            CASE
                WHEN order_sequence = 2
                THEN order_purchase_timestamp
            END
        ) AS second_order_date
    FROM customer_orders
    GROUP BY customer_id
) purchase_dates
WHERE second_order_date IS NOT NULL;


-- =========================================================
-- 4. Delivery Speed Improvement Trend
-- =========================================================

SELECT
    YEAR(order_purchase_timestamp) AS order_year,
    COUNT(order_id) AS total_orders,
    ROUND(
        AVG(
            DATEDIFF(
                order_delivered_customer_date,
                order_purchase_timestamp
            )
        )
    ) AS average_delivery_days
FROM orders
WHERE order_status = 'delivered'
GROUP BY order_year
ORDER BY order_year;


-- =========================================================
-- 5. Month-over-Month Customer Spending Trend
-- =========================================================

WITH monthly_spending AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        ROUND(AVG(oi.price), 2) AS average_customer_spend
    FROM orders o
    LEFT JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY order_month
)

SELECT
    order_month,
    average_customer_spend,
    LAG(average_customer_spend) OVER(
        ORDER BY order_month
    ) AS previous_month_spend,
    CONCAT(
        ROUND(
            (
                (
                    average_customer_spend
                    -
                    LAG(average_customer_spend) OVER(ORDER BY order_month)
                )
                /
                LAG(average_customer_spend) OVER(ORDER BY order_month)
            ) * 100,
            1
        ),
        '%'
    ) AS monthly_spending_growth
FROM monthly_spending
ORDER BY order_month;