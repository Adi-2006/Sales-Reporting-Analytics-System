# Sales Reporting & Analytics System

A relational database project built in **PostgreSQL** that models a retail sales
business and turns raw transactional data into ready-to-use business reports
using SQL Views. Built to practice schema design, multi-table joins,
aggregation, and window functions on realistic (generated) sales data.

---

## 📐 Entity-Relationship Overview

```
regions (1) ──< customers (1) ──< orders (1) ──< order_items >── (1) products
```

| Table         | Purpose                                   |
|---------------|--------------------------------------------|
| `regions`     | Sales regions (North, South, East, ...)    |
| `customers`   | Customer master data, linked to a region   |
| `products`    | Product catalog with category & price      |
| `orders`      | One row per order, with status             |
| `order_items` | Line items per order (product, qty, price) |

Schema is normalized to **3NF** — no repeating groups, no partial or
transitive dependencies. Foreign keys enforce referential integrity, and
`CHECK` constraints guard against invalid prices, quantities, and statuses.

---

## 📊 Reporting Views

Instead of re-writing the same joins every time a report is needed, the
project defines **six reusable Views** that sit on top of the raw tables:

| View                          | What it answers                                             |
|--------------------------------|--------------------------------------------------------------|
| `monthly_sales_totals`        | What's our revenue and order volume each month?              |
| `top_selling_products`        | Which products earn the most, ranked with `RANK()`?          |
| `revenue_by_region`           | Which regions generate the most revenue?                     |
| `customer_purchase_summary`   | How much has each customer spent, and how often do they buy? |
| `customer_value_tier`         | Which customers are High / Medium / Low value?                |
| `month_over_month_growth`     | Is revenue growing or shrinking month-to-month, using `LAG()`?|

### Example: `top_selling_products`

```sql
SELECT product_name, category, units_sold, total_revenue
FROM top_selling_products
ORDER BY revenue_rank
LIMIT 5;
```

| product_name       | category    | units_sold | total_revenue |
|--------------------|-------------|-----------:|---------------:|
| Standing Desk       | Furniture   | 50         | 649,950.00      |
| Office Chair        | Furniture   | 31         | 216,969.00      |
| Mechanical Keyboard | Electronics | 46         | 137,954.00      |
| Bluetooth Earbuds   | Electronics | 28         | 69,972.00       |
| Webcam HD           | Electronics | 37         | 66,563.00       |

### Example: `month_over_month_growth`

```sql
SELECT sales_month, total_revenue, pct_growth
FROM month_over_month_growth;
```

| sales_month | total_revenue | pct_growth |
|-------------|---------------:|-----------:|
| 2025-02-01  | 319,117.00     | —          |
| 2025-03-01  | 382,422.00     | +19.84%    |
| 2025-04-01  | 147,280.00     | -61.49%    |
| 2025-05-01  | 96,712.00      | -34.33%    |
| 2025-06-01  | 242,809.00     | +151.06%   |

---

## 🗂️ Project Structure

```
sales_reporting_project/
├── schema.sql          -- Table definitions, constraints, indexes
├── sample_data.sql      -- Sample dataset: 20 customers, 60 orders, 140 line items
├── views.sql            -- 6 reporting views
├── sample_queries.sql   -- Example usage of the views
└── README.md
```

---

## ⚙️ How to Run

```bash
# 1. Create a database
createdb sales_reporting

# 2. Build the schema
psql -d sales_reporting -f schema.sql

# 3. Load sample data
psql -d sales_reporting -f sample_data.sql

# 4. Create the reporting views
psql -d sales_reporting -f views.sql

# 5. Run example reports
psql -d sales_reporting -f sample_queries.sql
```

---

## 🧠 Key SQL Concepts Demonstrated

- **Schema Design & Normalization (3NF)** — clean separation of entities, no data redundancy
- **Multi-table JOINs** — combining customers, orders, order_items, and products
- **Aggregation (`GROUP BY`, `SUM`, `COUNT`, `HAVING`)** — building revenue and order summaries
- **Window Functions (`RANK()`, `LAG()`)** — ranking products and calculating period-over-period growth
- **Views** — encapsulating recurring report logic so it can be reused instead of rewritten
- **`CASE` expressions** — segmenting customers into value tiers
- **Constraints** — `CHECK`, `UNIQUE`, and foreign keys for data integrity

---

## 🔮 Possible Extensions

- Add a `refunds` table and a `net_revenue_by_month` view
- Materialize `monthly_sales_totals` as a `MATERIALIZED VIEW` and add a refresh schedule
- Build a small dashboard (e.g. with Python/Streamlit) on top of these views

---

**Tech stack:** PostgreSQL · SQL (DDL/DML, Views, Window Functions)
