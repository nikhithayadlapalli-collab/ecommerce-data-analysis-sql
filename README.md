# E-Commerce Data Analysis using SQL

## Project Overview
This project analyzes e-commerce sales, product performance, and customer purchasing behavior using relational SQL queries. It demonstrates data preparation, multi-table joins, conditional segmentation, and window functions to answer core business questions.

## Files Included
- `ecommerce_analysis.sql` — Complete SQL script with table schemas (`customers`, `products`, `orders`), sample dataset, and 7 analytical queries.
- `query_outputs.md` — Verified execution results for all 7 business queries.

## Key SQL Concepts Used
- Multi-table `INNER JOIN` operations
- Aggregations (`SUM`, `COUNT`, `ROUND`) with `GROUP BY` and `ORDER BY`
- Conditional logic using `CASE WHEN` for customer tiering
- Window functions (`RANK() OVER (PARTITION BY ...)`) for category-level ranking
- Data filtering for accurate revenue calculation (`WHERE order_status = 'Delivered'`)

## Key Business Insights
- **Total Net Revenue:** ₹37,750 across 9 delivered orders (with a 10% cancellation rate).
- **Top Category:** **Electronics** led revenue at ₹25,900 (7 units sold), followed by **Accessories** (₹5,750).
- **Top Cities:** **Bengaluru** (₹9,500) and **Mumbai** (₹8,500) generated the highest city-level revenue.
- **High-Value Customers:** Rahul Verma (₹9,500) and Sneha Patel (₹8,500) qualified as High-Value Customers (`>= ₹8,000`).
