# Rossmann Sales Analysis — Final Business Report

## 1. Project Overview

This project analyzes Rossmann store sales data using PostgreSQL. The objective was to explore sales performance, identify business trends, examine external factors, and develop data-driven business recommendations.

Three datasets were used:
- Sales Dataset
- Stores Dataset
- Features Dataset

## 2. Dataset Overview

| Metric | Result |
|---|---:|
| Total sales records | 421,570 |
| Total stores | 45 |
| Total departments | 81 |
| Features records | 8,190 |
| Sales date range | Feb 2010 – Oct 2012 |
| Total sales | 6,737,218,987.11 |

## 3. Data Cleaning and Transformation

- Created separate raw and cleaned tables.
- Converted text columns into appropriate numeric, date, and Boolean data types.
- Handled missing values represented by `NA`.
- Preserved original raw tables.
- Investigated negative and zero sales values.
- Verified record counts and data consistency.

## 4. Key Business Findings

### Overall Sales Performance
- Total sales reached 6.74 billion.
- Average weekly sales per store-department record were 15,981.26.
- Highest weekly sales were 693,099.36.
- Lowest weekly sales were -4,988.94.

### Store Performance
- Store 20 achieved the highest total sales of 301,397,792.46.
- Store 33 recorded the lowest total sales of 37,160,221.96.
- The top five stores contributed 21.55% of overall sales.

### Department Performance
- Department 92 achieved the highest sales of 483,943,341.87.
- Department 95 ranked second.
- Department 38 ranked third.

### Holiday Performance
- Holiday average sales were 17,035.82.
- Non-holiday average sales were 15,901.45.
- Non-holiday periods generated higher total sales because they contained significantly more records.

### Seasonal Sales Trends
- July recorded the highest combined monthly sales of 650,000,977.25.
- January recorded the lowest combined monthly sales of 332,598,438.49.

### External Factors Analysis
Temperature, fuel prices, markdowns, CPI, and unemployment were analyzed against weekly sales.

Sales performance varied across different ranges of these factors. No single factor was proven to be the direct cause of sales changes.

### Advanced SQL Findings
- Ranked stores and departments using window functions.
- Identified the top three departments in every store.
- Calculated monthly running totals.
- Analyzed month-over-month and year-over-year sales differences and growth percentages.
- Identified the sales contribution of individual stores.

## 5. Business Recommendations

### Recommendation 1: Improve Store and Department Performance
Identify high-performing stores and departments, investigate their successful practices, and evaluate whether those practices can improve lower-performing locations and departments.

### Recommendation 2: Holiday Promotions
Introduce targeted discounts and promotional packages during holiday periods. Focus on products with high holiday demand while monitoring profitability.

### Recommendation 3: Seasonal Sales Improvement
Identify products with strong January demand and offer relevant promotions. Analyze successful July sales strategies and evaluate their suitability for January.

### Recommendation 4: External Factors-Based Strategy
Consider temperature, fuel prices, markdowns, CPI, and unemployment when planning inventory, pricing, and promotional activities.

## 6. Conclusion

This project demonstrates how SQL can be used to clean, transform, analyze, and interpret retail sales data.

The analysis identified important differences in store and department performance, holiday sales behavior, seasonal trends, and external factors.

The findings can help management investigate sales opportunities, improve inventory planning, evaluate promotional strategies, and make more informed business decisions.

## 7. Tools and Technologies

- PostgreSQL
- SQL
- Common Table Expressions (CTEs)
- Window Functions
- Data Cleaning and Transformation
- Exploratory Data Analysis
- Business Analysis
