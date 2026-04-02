-- cohort_analysis.sql
-- Defines customer cohorts by first purchase month (not signup date)
-- and measures retention at 30, 60, and 90 days per cohort.

-- Step 1: Identify each customer's first purchase using ROW_NUMBER
WITH first_purchases AS (
    SELECT
        customer_id,
        order_date AS first_purchase_date,
        DATE_TRUNC('month', order_date) AS cohort_month
    FROM (
        SELECT
            customer_id,
            order_date,
            ROW_NUMBER() OVER (
                PARTITION BY customer_id
                ORDER BY order_date
            ) AS purchase_rank
        FROM orders
        WHERE status != 'cancelled'
    ) ranked
    WHERE purchase_rank = 1
),

-- Step 2: Find each customer's next purchase after their first
subsequent_orders AS (
    SELECT
        fp.customer_id,
        fp.cohort_month,
        fp.first_purchase_date,
        MIN(o.order_date) AS next_purchase_date
    FROM first_purchases fp
    JOIN orders o
        ON fp.customer_id = o.customer_id
        AND o.order_date > fp.first_purchase_date
        AND o.status != 'cancelled'
    GROUP BY fp.customer_id, fp.cohort_month, fp.first_purchase_date
),


cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT customer_id) AS cohort_size
    FROM first_purchases
    GROUP BY cohort_month
)


SELECT
    fp.cohort_month,
    COUNT(DISTINCT fp.customer_id) AS cohort_size,
    ROUND(100.0 * COUNT(DISTINCT CASE
        WHEN so.next_purchase_date <= fp.first_purchase_date + INTERVAL '30 days'
        THEN fp.customer_id END) / COUNT(DISTINCT fp.customer_id), 1) AS retention_30d,
    ROUND(100.0 * COUNT(DISTINCT CASE
        WHEN so.next_purchase_date <= fp.first_purchase_date + INTERVAL '60 days'
        THEN fp.customer_id END) / COUNT(DISTINCT fp.customer_id), 1) AS retention_60d,
    ROUND(100.0 * COUNT(DISTINCT CASE
        WHEN so.next_purchase_date <= fp.first_purchase_date + INTERVAL '90 days'
        THEN fp.customer_id END) / COUNT(DISTINCT fp.customer_id), 1) AS retention_90d
FROM first_purchases fp
LEFT JOIN subsequent_orders so ON fp.customer_id = so.customer_id
GROUP BY fp.cohort_month
ORDER BY fp.cohort_month;