# Task 3 – SQL for Data Analysis (Data Analyst Internship)

Analysis of an e-commerce database (10 customers, 8 products, 15 orders, 28 order items) using SQL.

**Tool:** MySQL

## Repository contents
| Path | What it is |
|---|---|
| `data/` | The 4 source CSVs (customers, products, orders, order_items) |
| `schema.sql` | `CREATE TABLE` statements with primary/foreign keys |
| `queries.sql` | **All 38 queries** (the main deliverable), grouped by topic |
| `run_queries.py` | Loads the CSVs, runs every query, saves output and screenshots |
| `output/results.txt` | Text output of every query |
| `screenshots/` | One PNG per query showing the SQL and its result |
| `ecommerce.db` | The ready-to-open SQLite database |

## How to run
```bash
python run_queries.py         

```
##  For which SQL Concept uesd 
| No. | SQL concept | Query |
|---|---|---|---|
| 1 | SELECT | Display all customers 
| 2 | WHERE | Find orders above ₹1,000 
| 3 | ORDER BY | Sort orders by amount 
| 4 | GROUP BY | Calculate sales by city 
| 5 | COUNT | Count total customers 
| 6 | SUM | Calculate total revenue 
| 7 | AVG | Calculate average order value 
| 8 | INNER JOIN | Display orders with customer names 
| 9 | LEFT JOIN | Display all customers and their orders 
| 10 | RIGHT JOIN | Display all orders and matching customers
| 11 | Subquery | Find orders above average order value 
| 12 | Aggregate analysis | Find top-selling products 
| 13 | View | Create a customer sales view 
| 14 | Index | Create an index on customer ID 
| 15 | Business analysis | Find monthly revenue 

## Key findings (cancelled orders excluded)
- **Total revenue: ₹28,700** from 14 orders and 43 units.
- **ARPU: ₹2,870** (28,700 ÷ 10 paying customers).
- **Electronics is the top category** (₹14,250, ~50% of revenue); Bluetooth Speaker is the #1 product (₹7,200).
- **Monthly revenue:** Apr ₹9,850 → May ₹12,150 → Jun ₹6,700 (the dataset has orders only up to 11 June).
- **Pune has the most customers (3) and the most revenue (₹7,150)**; Bengaluru's Rohan Das is the top spender (₹4,850).
- Myra Nair (Pune) is the only customer with no delivered order (her order is still Processing).
- **Indexing:** the plan for `WHERE customer_id = 3` on `orders` changed from `SCAN o` (full table scan) to `SEARCH o USING INDEX idx_orders_customer`. On 15 rows the speed gain is invisible, but the same change matters at millions of rows.

