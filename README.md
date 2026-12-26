# Rossmann Sales Analysis Using PostgreSQL

## Project Overview
This project focuses on analyzing Rossmann store sales data using PostgreSQL. The goal is to explore sales performance, identify trends, evaluate store and department performance, and generate data-driven business recommendations.

## Project Objectives
- Analyze overall sales performance.
- Identify top-performing and low-performing stores.
- Evaluate department-wise sales performance.
- Compare holiday and non-holiday sales.
- Analyze monthly, yearly, and seasonal sales trends.
- Explore relationships between sales and external factors.
- Use advanced SQL techniques to generate business insights.

## Dataset Overview
The project uses three datasets:

| Dataset | Records | Description |
|---|---:|---|
| Sales | 421,570 | Weekly sales by store and department |
| Stores | 45 | Store information, type, and size |
| Features | 8,190 | External factors such as temperature, fuel price, markdowns, CPI, and unemployment |

**Sales date range:** February 5, 2010 – October 26, 2012.

## Tools & Technologies
- PostgreSQL
- SQL
- SQL CTEs
- Aggregate Functions
- JOINs
- Window Functions
- RANK, DENSE_RANK, ROW_NUMBER
- LAG
- CASE WHEN
- Data Cleaning and Transformation

## Project Workflow

### 1. Data Import
- Created raw tables for all three datasets.
- Imported CSV files into PostgreSQL.
- Verified imported record counts.

### 2. Data Exploration
- Explored table structures and records.
- Analyzed sales distributions.
- Examined store, department, and time-based performance.

### 3. Data Quality Audit
- Checked missing and duplicate records.
- Identified invalid values and date formats.
- Investigated negative and zero sales.
- Examined missing and negative external-factor values.

### 4. Data Cleaning & Transformation
- Created separate cleaned tables.
- Converted text columns into appropriate data types.
- Handled `NA` values by converting them to NULL.
- Preserved original raw tables.

### 5. Business Data Analysis
- Analyzed overall, store-wise, and department-wise sales.
- Compared holiday and non-holiday performance.
- Examined monthly and yearly sales trends.
- Investigated store size and external factors.

### 6. Advanced SQL Analysis
- Ranked stores and departments.
- Compared RANK and DENSE_RANK.
- Used ROW_NUMBER to identify top departments.
- Calculated monthly running totals.
- Analyzed month-over-month and year-over-year changes.
- Calculated top-five store sales contribution.

### 7. Business Insights & Recommendations
- Summarized business performance.
- Identified high- and low-performing stores and departments.
- Evaluated seasonal and holiday sales patterns.
- Developed recommendations based on the analysis.

## Key Business Findings

- Total recorded sales were approximately **6.74 billion**.
- Store 20 was the highest-performing store, with sales of **301.40 million**.
- Store 33 was the lowest-performing store, with sales of **37.16 million**.
- The top five stores contributed **21.55%** of total sales.
- Department 92 generated the highest sales, approximately **483.94 million**.
- Average weekly sales were higher during holiday records than non-holiday records.
- July had the highest combined monthly sales, while January had the lowest.
- Sales varied across different temperature, fuel-price, markdown, CPI, and unemployment ranges.

## Business Recommendations

1. **Improve Store and Department Performance:** Study successful stores and departments and evaluate suitable practices for lower-performing areas.
2. **Holiday Promotions:** Introduce targeted promotional offers on products with high holiday demand while monitoring profit margins.
3. **Seasonal Sales Planning:** Analyze January demand and evaluate successful July sales strategies for suitable seasonal improvements.
4. **External Factors-Based Strategy:** Consider weather, fuel prices, markdowns, CPI, and unemployment when planning inventory, pricing, and promotions.

## Important Note
The analysis identifies patterns and associations in the available dataset. It does not establish that external factors directly cause changes in sales.

## Repository Structure

```text
Sales_Analysis_SQL_Project/
│
├── Sales_Analysis.sql
├── README.md
├── Final_Business_Report.md
├── sales data-set.csv
├── stores data-set.csv
└── Features data set.csv
```

## Conclusion
This project demonstrates the use of PostgreSQL for data exploration, data quality auditing, data cleaning, business analysis, and advanced SQL techniques. It also shows how SQL analysis can support practical business insights and decision-making.

---
**Project:** Rossmann Sales Analysis  
**Database:** PostgreSQL  
**Language:** SQL