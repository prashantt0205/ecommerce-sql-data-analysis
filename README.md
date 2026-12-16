# E-Commerce Data Analysis Using SQL

## Project Overview

This project focuses on analysing an e-commerce business using SQL to extract meaningful business insights from sales, customer, product, order, payment, and return data.

The objective is to explore business performance, identify sales trends, understand customer purchasing behaviour, evaluate payment performance, and analyse product performance using SQL.

The project uses a relational database containing six interconnected tables and 8,800 records.

## Tools & Technologies

- **Database:** MySQL
- **SQL Environment:** MySQL Workbench
- **Language:** SQL
- **Documentation:** Markdown
- **Version Control:** Git and GitHub (planned)

## Database Structure

The project uses a relational database named `ecommerce_analysis`, consisting of six tables.

| Table Name | Records | Description |

| customers | 500 | Stores customer information |
| products | 100 | Stores product details, categories, and prices |
| orders | 2,000 | Contains customer order information |
| order_items | 4,000 | Contains individual products purchased in each order |
| payments | 2,000 | Stores payment transaction details |
| returns | 200 | Stores information about returned items |

**Total Records: 8,800**

### Table Relationships

- `customers` → `orders` (customer_id)
- `orders` → `order_items` (order_id)
- `products` → `order_items` (product_id)
- `orders` → `payments` (order_id)
- `order_items` → `returns` (order_item_id)

## Business Objectives

The main objective of this project is to analyse e-commerce business performance and answer important business questions using SQL.

The analysis focuses on the following areas:

1. **Product Performance:** Identify the top 10 revenue-generating products.
2. **Sales Trends:** Analyse monthly revenue.
3. **Geographical Performance:** Identify the top revenue-generating cities.
4. **Customer Analysis:** Identify the top 10 customers by revenue.
5. **Category Performance:** Compare revenue across product categories.
6. **Order Analysis:** Calculate the order cancellation rate.
7. **Payment Analysis:** Analyse transactions by payment method.
8. **Payment Status:** Evaluate successful, failed, and pending payments.
9. **Return Analysis:** Calculate the product return rate.
10. **Order Status:** Analyse delivered, shipped, cancelled, and processing orders.
11. **Product Demand:** Identify the best-selling products by quantity.
12. **Customer Purchasing Behaviour:** Analyse customer purchasing frequency.

## Advanced SQL Concepts

The project uses various SQL techniques to perform advanced data analysis.

### SQL Fundamentals
- SELECT, WHERE, ORDER BY
- GROUP BY and HAVING
- INNER JOIN and LEFT JOIN
- Aggregate Functions (SUM, COUNT, AVG, MIN, MAX)
- CASE Statements

### Advanced SQL
- Subqueries
- Common Table Expressions (CTEs)
- Multiple CTEs
- ROW_NUMBER()
- RANK()
- DENSE_RANK()
- PARTITION BY
- LAG() and LEAD()
- Running Totals
- Moving Averages
- Month-over-Month Revenue Growth
- Customer Segmentation
- First and Last Purchase Analysis
- Top N Products per Category

## Key Business Insights

The SQL analysis revealed the following findings:

1. **Order Performance:** Out of 2,000 orders, 1,440 were delivered, representing 72% of all orders.

2. **Order Cancellations:** The business recorded 171 cancelled orders, resulting in a cancellation rate of 8.55%.

3. **Payment Performance:** 1,625 transactions were successful (81.25%), 268 failed (13.40%), and 107 remained pending (5.35%).

4. **Product Returns:** Out of 4,000 order items, 200 were returned, resulting in a return rate of 5%.

5. **Customer Revenue:** Arjun Deshmukh ranked first in the customer revenue analysis based on delivered orders.

6. **Order Status Distribution:** The dataset also contained 245 shipped orders and 144 processing orders.

These findings provide an overview of order performance, payment reliability, product returns, and customer revenue contribution.


## Project Folder Structure

```text
ecommreceanalysis/
│
├── ecommerceenalysi.sql
│
├── 03_Business_Analysis.sql
│
├── 04_Advanced_SQL.sql
│
└── README.md
```

### File Descriptions

- `ecommerceenalysi.sql` – Original complete SQL project and backup.
- `03_Business_Analysis.sql` – Contains 12 business analysis questions and their SQL queries.
- `04_Advanced_SQL.sql` – Contains 15 advanced SQL exercises and queries.
- `README.md` – Project documentation, objectives, database structure, and key findings.
```

Project Folder Structure

ecommreceanalysis/
│
├── ecommerce_analysis.sql
│
├── Business_Analysis.sql
│
├── Advanced_sql_queries.sql
│
└── README.md

File Descriptions

ecommrece_analysis.sql – Original complete SQL project and backup.

business_Analysis.sql – Contains 12 business analysis questions and their SQL queries.

Advanced_sql_queries.sql – Contains 15 advanced SQL exercises and queries.

README.md – Project documentation, objectives, database structure, and key findings.
