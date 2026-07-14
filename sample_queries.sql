-- ============================================================
-- Sample Queries: How the reporting views are used
-- ============================================================

-- 1. Show this month's revenue and average order value trend
SELECT * FROM monthly_sales_totals;

-- 2. Top 5 products by revenue this quarter
SELECT product_name, category, units_sold, total_revenue
FROM top_selling_products
ORDER BY revenue_rank
LIMIT 5;

-- 3. Which region is driving the most revenue?
SELECT * FROM revenue_by_region;

-- 4. Find high-value customers for a loyalty campaign
SELECT full_name, region_name, lifetime_spend, value_tier
FROM customer_value_tier
WHERE value_tier = 'High Value'
ORDER BY lifetime_spend DESC;

-- 5. Track month-over-month growth to spot trends
SELECT sales_month, total_revenue, pct_growth
FROM month_over_month_growth;

-- 6. Combine views with a fresh filter: top product per region
--    (demonstrates views can still be joined/filtered like tables)
SELECT r.region_name, tp.product_name, tp.total_revenue
FROM revenue_by_region r
JOIN top_selling_products tp ON tp.revenue_rank = 1
ORDER BY r.total_revenue DESC;
