
-- Query 1:

WITH monthly_segment_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_date) AS month,
        c.segment,
        ROUND(SUM(oi.unit_price * oi.quantity)::numeric, 2) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.status != 'cancelled'
    GROUP BY DATE_TRUNC('month', o.order_date), c.segment
)
SELECT
    month,
    segment,
    revenue,
    
    SUM(revenue) OVER (
        PARTITION BY segment
        ORDER BY month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total,
    
    LAG(revenue) OVER (
        PARTITION BY segment
        ORDER BY month
    ) AS prev_month_revenue,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (
        PARTITION BY segment ORDER BY month))
        / NULLIF(LAG(revenue) OVER (
        PARTITION BY segment ORDER BY month), 0), 1) AS mom_growth_pct
FROM monthly_segment_revenue
ORDER BY segment, month;

-- Query 2:

WITH monthly_category_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_date) AS month,
        p.category,
        ROUND(SUM(oi.unit_price * oi.quantity)::numeric, 2) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status != 'cancelled'
    GROUP BY DATE_TRUNC('month', o.order_date), p.category
)
SELECT
    month,
    category,
    revenue,
    
    ROUND(100.0 * revenue / SUM(revenue) OVER (
        PARTITION BY month
    ), 1) AS category_share_pct,

    ROUND(AVG(revenue) OVER (
        PARTITION BY category
        ORDER BY month
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    )::numeric, 2) AS revenue_3month_ma,
    
    ROUND(100.0 * (revenue - LAG(revenue) OVER (
        PARTITION BY category ORDER BY month))
        / NULLIF(LAG(revenue) OVER (
        PARTITION BY category ORDER BY month), 0), 1) AS mom_growth_pct
FROM monthly_category_revenue
ORDER BY month, category_share_pct DESC;