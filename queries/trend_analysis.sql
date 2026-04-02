-- trend_analysis.sql

WITH daily_stats AS (
    SELECT
        o.order_date,
        ROUND(SUM(oi.unit_price * oi.quantity)::numeric, 2) AS daily_revenue,
        COUNT(DISTINCT o.order_id) AS daily_orders
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status != 'cancelled'
    GROUP BY o.order_date
)
SELECT
    order_date,
    daily_revenue,
    daily_orders,
    
    ROUND(AVG(daily_revenue) OVER (
        ORDER BY order_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    )::numeric, 2) AS revenue_7day_ma,
    
    ROUND(AVG(daily_revenue) OVER (
        ORDER BY order_date
        ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
    )::numeric, 2) AS revenue_30day_ma,
    
    ROUND(AVG(daily_orders) OVER (
        ORDER BY order_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    )::numeric, 1) AS orders_7day_ma
FROM daily_stats
ORDER BY order_date;