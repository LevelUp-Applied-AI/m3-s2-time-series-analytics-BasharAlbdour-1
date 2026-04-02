-- growth_analysis.sql

-- Section 1: Month-over-month revenue and order volume growth
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_date) AS month,
        ROUND(SUM(oi.unit_price * oi.quantity)::numeric, 2) AS total_revenue,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status != 'cancelled'
    GROUP BY DATE_TRUNC('month', o.order_date)
)
SELECT
    month,
    total_revenue,
    total_orders,
    LAG(total_revenue) OVER (ORDER BY month) AS prev_month_revenue,
    LAG(total_orders) OVER (ORDER BY month) AS prev_month_orders,
    ROUND(100.0 * (total_revenue - LAG(total_revenue) OVER (ORDER BY month))
        / LAG(total_revenue) OVER (ORDER BY month), 1) AS revenue_growth_pct,
    ROUND(100.0 * (total_orders - LAG(total_orders) OVER (ORDER BY month))
        / LAG(total_orders) OVER (ORDER BY month), 1) AS order_volume_growth_pct
FROM monthly_revenue
ORDER BY month;

-- Section 2: Quarter-over-quarter revenue, customer, and AOV growth
WITH quarterly_revenue AS (
    SELECT
        DATE_TRUNC('quarter', o.order_date) AS quarter,
        ROUND(SUM(oi.unit_price * oi.quantity)::numeric, 2) AS total_revenue,
        COUNT(DISTINCT o.order_id) AS total_orders,
        COUNT(DISTINCT o.customer_id) AS unique_customers,
        ROUND(SUM(oi.unit_price * oi.quantity)::numeric /
            COUNT(DISTINCT o.order_id), 2) AS avg_order_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status != 'cancelled'
    GROUP BY DATE_TRUNC('quarter', o.order_date)
)
SELECT
    quarter,
    total_revenue,
    total_orders,
    unique_customers,
    avg_order_value,
    LAG(total_revenue) OVER (ORDER BY quarter) AS prev_quarter_revenue,
    ROUND(100.0 * (total_revenue - LAG(total_revenue) OVER (ORDER BY quarter))
        / LAG(total_revenue) OVER (ORDER BY quarter), 1) AS qoq_revenue_growth,
    ROUND(100.0 * (unique_customers - LAG(unique_customers) OVER (ORDER BY quarter))
        / LAG(unique_customers) OVER (ORDER BY quarter), 1) AS qoq_customer_growth,
    ROUND(100.0 * (avg_order_value - LAG(avg_order_value) OVER (ORDER BY quarter))
        / LAG(avg_order_value) OVER (ORDER BY quarter), 1) AS qoq_aov_growth
FROM quarterly_revenue
ORDER BY quarter;