-- ============================================================
-- Sales Reporting & Analytics System
-- Views: Recurring Business Reports
-- ============================================================

-- ------------------------------------------------------------
-- 1. monthly_sales_totals
-- Total revenue, order count, and average order value per month
-- (excludes cancelled orders)
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW monthly_sales_totals AS
SELECT
    DATE_TRUNC('month', o.order_date)::DATE AS sales_month,
    COUNT(DISTINCT o.order_id)              AS total_orders,
    SUM(oi.quantity * oi.unit_price)        AS total_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price) / COUNT(DISTINCT o.order_id), 2
    )                                        AS avg_order_value
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Completed'
GROUP BY DATE_TRUNC('month', o.order_date)
ORDER BY sales_month;


-- ------------------------------------------------------------
-- 2. top_selling_products
-- Ranks products by total revenue and units sold, using a
-- window function so ties are handled cleanly
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW top_selling_products AS
SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(oi.quantity)                        AS units_sold,
    SUM(oi.quantity * oi.unit_price)        AS total_revenue,
    RANK() OVER (
        ORDER BY SUM(oi.quantity * oi.unit_price) DESC
    )                                        AS revenue_rank
FROM order_items oi
JOIN orders o   ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'Completed'
GROUP BY p.product_id, p.product_name, p.category
ORDER BY revenue_rank;


-- ------------------------------------------------------------
-- 3. revenue_by_region
-- Total revenue and customer count broken down by region
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW revenue_by_region AS
SELECT
    r.region_name,
    COUNT(DISTINCT c.customer_id)           AS total_customers,
    COUNT(DISTINCT o.order_id)              AS total_orders,
    SUM(oi.quantity * oi.unit_price)        AS total_revenue
FROM regions r
JOIN customers c   ON c.region_id = r.region_id
JOIN orders o       ON o.customer_id = c.customer_id AND o.status = 'Completed'
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY r.region_name
ORDER BY total_revenue DESC;


-- ------------------------------------------------------------
-- 4. customer_purchase_summary
-- Per-customer lifetime spend, order count, and average order
-- value — useful for identifying high-value customers
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW customer_purchase_summary AS
SELECT
    c.customer_id,
    c.full_name,
    r.region_name,
    COUNT(DISTINCT o.order_id)              AS total_orders,
    SUM(oi.quantity * oi.unit_price)        AS lifetime_spend,
    ROUND(
        SUM(oi.quantity * oi.unit_price) / COUNT(DISTINCT o.order_id), 2
    )                                        AS avg_order_value
FROM customers c
JOIN regions r      ON r.region_id = c.region_id
JOIN orders o        ON o.customer_id = c.customer_id AND o.status = 'Completed'
JOIN order_items oi  ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.full_name, r.region_name
ORDER BY lifetime_spend DESC;


-- ------------------------------------------------------------
-- 5. customer_value_tier
-- Segments customers into spend tiers (High/Medium/Low) using
-- CASE logic layered on top of customer_purchase_summary
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW customer_value_tier AS
SELECT
    cps.*,
    CASE
        WHEN lifetime_spend >= 15000 THEN 'High Value'
        WHEN lifetime_spend >= 6000  THEN 'Medium Value'
        ELSE 'Low Value'
    END AS value_tier
FROM customer_purchase_summary cps;


-- ------------------------------------------------------------
-- 6. month_over_month_growth
-- Uses LAG() to compare each month's revenue to the previous
-- month and calculate % growth
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW month_over_month_growth AS
SELECT
    sales_month,
    total_revenue,
    LAG(total_revenue) OVER (ORDER BY sales_month)     AS prev_month_revenue,
    ROUND(
        (total_revenue - LAG(total_revenue) OVER (ORDER BY sales_month))
        / NULLIF(LAG(total_revenue) OVER (ORDER BY sales_month), 0) * 100, 2
    )                                                    AS pct_growth
FROM monthly_sales_totals
ORDER BY sales_month;
