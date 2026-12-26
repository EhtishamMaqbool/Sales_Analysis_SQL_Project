CREATE TABLE sales_raw (
    store TEXT,
    dept TEXT,
    date TEXT,
    weekly_sales TEXT,
    isholiday TEXT
);

CREATE TABLE stores_raw (
    store TEXT,
    type TEXT,
    size TEXT
);

CREATE TABLE features_raw (
    store TEXT,
    date TEXT,
    temperature TEXT,
    fuel_price TEXT,
    markdown1 TEXT,
    markdown2 TEXT,
    markdown3 TEXT,
    markdown4 TEXT,
    markdown5 TEXT,
    cpi TEXT,
    unemployment TEXT,
    isholiday TEXT
);

-- PHASE 1: PROJECT SETUP & DATA IMPORT
-- Purpose:
-- Create the required raw tables and import the Walmart
-- sales dataset into PostgreSQL.
--
-- Dataset Tables:
-- 1. sales_raw
-- 2. stores_raw
-- 3. features_raw
--
-- Objective:
-- Prepare the dataset for data exploration, data quality
-- assessment, cleaning, and business analysis.
--
-- Data Import Verification:
-- Check whether all required tables exist and confirm
-- that the expected records have been imported.



SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_name IN (
    'sales_raw',
    'stores_raw',
    'features_raw'
);



SELECT
    'sales_raw' AS table_name,
    COUNT(*) AS total_rows
FROM sales_raw

UNION ALL

SELECT
    'stores_raw',
    COUNT(*)
FROM stores_raw

UNION ALL

SELECT
    'features_raw',
    COUNT(*)
FROM features_raw;

-- Task 1:
-- Verify that all three raw tables exist in the public schema
-- and check the total number of imported records in each table.


SELECT COUNT(*) FROM sales_raw;

SELECT COUNT(*) FROM stores_raw;

SELECT COUNT(*) FROM features_raw;



-- PHASE 2: DATA EXPLORATION

-- Purpose:
-- Explore the Walmart sales dataset to understand its
-- structure, size, date coverage, sales distribution,
-- store performance, and department performance.
--
-- Objective:
-- Understand the dataset before performing data quality
-- checks and cleaning operations.
--
-- Analysis Areas:
-- 1. Table structure and data types
-- 2. Sample records
-- 3. Unique stores and departments
-- 4. Sales date range
-- 5. Overall sales statistics
-- 6. Negative sales analysis
-- 7. Holiday vs non-holiday sales
-- 8. Store performance
-- 9. Department performance




-- Task 1: Inspect Column Names and Data Types
--
-- Purpose:
-- Examine the structure of the sales_raw table and
-- identify the data type of each column.
SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_name = 'sales_raw'
ORDER BY ordinal_position;

-- Business/Technical Observation:
-- All five columns are currently stored as TEXT.
-- Numeric and date columns will require proper data
-- type conversion during the data cleaning phase.



-- Task 2: Preview Sample Records
--
-- Purpose:
-- Retrieve the first 10 records to understand the
-- format and structure of the sales data.
select * 
from sales_raw
limit 10;
-- Observation:
-- The dataset contains store IDs, department IDs,
-- dates, weekly sales, and holiday indicators.
-- Dates are stored in DD/MM/YYYY format.



-- Task 3: Identify Unique Stores and Departments
--
-- Purpose:
-- Count the distinct stores and departments available
-- in the sales dataset.
SELECT
count(distinct store) as unique_stores,
count(distinct dept) as unique_department
from sales_raw;
-- Observation:
-- The dataset contains 45 unique stores and
-- 81 unique departments across all stores.
--
-- Business Insight:
-- This provides an overview of the retail network
-- and its department coverage.


-- Task 4: Identify First and Last Sales Dates
--
-- Purpose:
-- Find the earliest and latest sales dates available
-- in the dataset.
SELECT
min(to_date(date,'DD/MM/YYYY')) as first_sale_date,
max(to_date(date,'DD/MM/YYYY')) as last_sale_date
from sales_raw;
-- Observation:
-- Sales records cover the period from
-- 05 February 2010 to 26 October 2012.
--
-- Business Insight:
-- This date range allows analysis of sales trends
-- over approximately 2 years and 8 months.



-- Task 5: Calculate Overall Total Sales

-- Purpose:
-- Calculate the sum of weekly sales across all records.
SELECT
sum(weekly_sales::numeric) as total_sales
from sales_raw;
-- Observation:
-- Total recorded sales amount to approximately
-- $6.737 billion.
--
-- Note:
-- This is the raw total and includes negative sales records.



-- Task 6: Calculate Average Weekly Sales
--
-- Purpose:
-- Calculate the average sales value across all records.
SELECT
avg(weekly_sales::numeric) as average_sales
from sales_raw;
-- Observation:
-- Average sales per Store-Department-Week record
-- are approximately $15,981.26.
--
-- Business Insight:
-- This provides a general understanding of the
-- average sales value at the record level.



-- Task 7: Identify Highest Weekly Sales
--
-- Purpose:
-- Find the maximum weekly sales value across all records.
SELECT
max(weekly_sales::numeric) as highest_sales
from sales_raw;
-- Observation:
-- The highest recorded sales value is $693,099.36.
--
-- Business Insight:
-- Identifying the highest sales record helps highlight
-- exceptional sales performance.




-- Identify the store, department, and date associated
-- with the highest recorded weekly sales.
SELECT
store,
dept,
weekly_sales,
date  
from sales_raw
where weekly_sales::numeric = 693099.36;
-- Observation:
-- Store 10, Department 72 recorded the highest sales
-- of $693,099.36 on 26 November 2010.



-- Task 8: Identify Lowest Weekly Sales
--
-- Purpose:
-- Find the minimum weekly sales value across all records.
select
min(weekly_sales::numeric) as lowest_sales
from sales_raw;
-- Observation:
-- The lowest recorded sales value is -$4,988.94.
--
-- Business Insight:
-- Negative sales may indicate refunds, returns,
-- or accounting adjustments.



-- Identify the store, department, and date associated
-- with the lowest recorded weekly sales.
select
store,
dept,
weekly_sales,
date 
from sales_raw
where weekly_sales::numeric = -4988.94;
-- Store 28, Department 6 recorded the lowest weekly sales
-- of -4,988.94 on 08 October 2010.
-- Negative sales may indicate returns, refunds, or accounting adjustments.



-- Task 9: Identify Negative Sales Records
--
-- Purpose:
-- Count the number of records where weekly sales
-- are below zero.
select
count(*) as negative_sales
from sales_raw
where weekly_sales::numeric<0;
-- A total of 1,285 records contain negative sales,
-- representing approximately 0.31% of all records.
--
-- Business Insight:
-- Negative sales records should be investigated
-- before deciding how to handle them during cleaning.



-- Task 10: Compare Total Sales During Holiday
-- and Non-Holiday Weeks
--
-- Purpose:
-- Calculate total sales separately for holiday
-- and non-holiday weeks.
select
isholiday,
sum(weekly_sales::numeric) as total_sales
from sales_raw
group by isholiday
order by total_sales desc;
-- Observation:
-- Non-holiday weeks generated approximately
-- $6.23 billion in total sales.
-- Holiday weeks generated approximately
-- $505.30 million in total sales.
--
-- Business Insight:
-- Non-holiday weeks have higher total sales,
-- but the number of records in each group differs.



-- Task 11: Compare Average Sales During Holiday
-- and Non-Holiday Weeks
--
-- Purpose:
-- Calculate the number of records and average sales
-- for holiday and non-holiday weeks.
select
isholiday,
count(*) as total_records,
avg(weekly_sales::numeric) as average_sales
from sales_raw
group by isholiday
order by average_sales desc;
-- Observation:
-- Holiday average sales: $17,035.82.
-- Non-holiday average sales: $15,901.45.
--
-- Business Insight:
-- Holiday weeks have approximately 7.13% higher
-- average sales per record than non-holiday weeks.
--
-- Note:
-- Holiday indicates a week containing a designated
-- holiday event, not necessarily a full week of holidays.



-- Task 12: Calculate Total Sales by Store
--
-- Purpose:
-- Calculate total sales separately for all 45 stores.
select
store,
sum(weekly_sales::numeric) as store_sales
from sales_raw
group by store
order by store_sales desc;
-- Observation:
-- Store 20 generated the highest total sales
-- of approximately $301.40 million.
-- Store 33 generated the lowest total sales
-- of approximately $37.16 million.
--
-- Business Insight:
-- Sales performance varies significantly across stores.



-- Task 13: Identify Top 5 Stores by Total Sales
--
-- Purpose:
-- Identify the five highest-performing stores
-- based on their total recorded sales.
select
store,
sum(weekly_sales::numeric) as store_sales
from sales_raw
group by store
order by store_sales desc
limit 5;
-- Observation:
-- Store 20 ranked first, followed by Store 4,
-- Store 14, Store 13, and Store 2.
--
-- Business Insight:
-- These stores represent the top sales performers
-- and can be investigated further to understand
-- their performance drivers.



-- Task 14: Identify Lowest 5 Stores by Total Sales
--
-- Purpose:
-- Identify the five stores with the lowest
-- total recorded sales.
SELECT
    store,
    SUM(weekly_sales::NUMERIC) AS store_sales
FROM sales_raw
GROUP BY store
ORDER BY store_sales ASC
LIMIT 5;
-- Observation:
-- Store 33 recorded the lowest sales, followed
-- by Store 44, Store 5, Store 36, and Store 38.
--
-- Business Insight:
-- These stores may require further investigation
-- to identify possible reasons for lower sales.



-- Task 15: Identify Top 10 Departments by Total Sales
--
-- Purpose:
-- Calculate total sales for each department and
-- identify the top 10 departments.
select
dept,
sum(weekly_sales::numeric) as department_sales
from sales_raw
group by dept
order by department_sales desc
limit 10;
-- Observation:
-- Department 92 generated the highest total sales
-- of approximately $483.94 million.
-- Department 95 ranked second with $449.32 million.
--
-- Business Insight:
-- Departments 92 and 95 are the strongest sales
-- contributors based on total recorded sales.




-- Task 16: Identify Lowest 10 Departments by Total Sales
--
-- Purpose:
-- Identify the ten departments with the lowest
-- total recorded sales.
select
dept,
sum(weekly_sales::numeric) as department_sales
from sales_raw
group by dept
order by department_sales asc
limit 10;
-- Observation:
-- Department 47 recorded the lowest total sales
-- of -$4,962.93.
-- Departments 43 and 39 also recorded very low sales.
--
-- Business Insight:
-- These departments require further investigation
-- to understand their unusual or low sales performance.


-- Task 17: Total Sales by Store Type
--
-- Purpose:
-- Calculate total sales for each store type (A, B, and C)
-- by joining the sales_raw and stores_raw tables.
select
st.type,
sum(s.weekly_sales::numeric) as total_sales
from sales_raw as s
inner join stores_raw as st
on s.store=st.store
group by st.type
order by total_sales desc;
-- Observation:
-- Store Type A generated the highest total sales
-- of approximately $4.33 billion.
-- Store Type B generated approximately $2.00 billion,
-- while Store Type C generated approximately $405.50 million.
--
-- Business Insight:
-- Store Type A is the largest contributor to total
-- recorded sales, followed by Store Type B and C.




-- Task 18: Count Stores by Store Type
--
-- Purpose:
-- Count the number of stores available in each
-- store category (A, B, and C).
-- Objective:
-- Understand the distribution of stores across
-- different store types.
select
type,
count(*) as total_stores
from stores_raw
group by type 
order by total_stores desc;
-- Store Type A has the highest number of stores (22),
-- followed by Type B with 17 stores.
-- Store Type C has the lowest number of stores (6).
-- Type A represents the largest portion of the retail network.




-- Task 19: Average Store Size by Store Type
--
-- Purpose:
-- Calculate the average store size for each store type.
--
-- Objective:
-- Compare the average size of Type A, B, and C stores
-- to understand differences in store size.

SELECT
    type,
    AVG(size::NUMERIC) AS average_store_size
FROM stores_raw
GROUP BY type
ORDER BY average_store_size DESC;
-- Observation:
-- Type A has the highest average store size
-- of approximately 177,248.
-- Type B has an average size of approximately 101,191.
-- Type C has the smallest average size
-- of approximately 40,542.
--
-- Business Insight:
-- Type A stores are considerably larger on average
-- than Type B and Type C stores.


-- Task 20: Average Total Sales per Store by Store Type
--
-- Purpose:
-- Calculate the average total sales per store
-- for each store type (A, B, and C).

WITH store_sales AS (
    SELECT
        s.store,
        st.type,
        SUM(s.weekly_sales::NUMERIC) AS total_sales
    FROM sales_raw AS s
    INNER JOIN stores_raw AS st
        ON s.store = st.store
    GROUP BY s.store, st.type
)

SELECT
    type,
    AVG(total_sales) AS average_store_sales
FROM store_sales
GROUP BY type
ORDER BY average_store_sales DESC;
-- Observation:
-- Type A has the highest average store sales
-- of approximately 196.86 million.
--
-- Type B has average store sales of approximately
-- 117.69 million.
--
-- Type C has the lowest average store sales
-- of approximately 67.58 million.
--
-- Business Insight:
-- Type A stores generate higher average total sales
-- per store compared to Type B and Type C.



-- Task 21: Monthly Total Sales Analysis
--
-- Purpose:
-- Calculate total sales for each month.
--
-- Objective:
-- Identify the months with the highest and lowest
-- total sales.

SELECT
    DATE_TRUNC('month',TO_DATE(date, 'DD/MM/YYYY')) AS sales_month,
    SUM(weekly_sales::NUMERIC) AS monthly_sales
FROM sales_raw
GROUP BY sales_month
ORDER BY sales_month;
-- Observation:
-- December 2010 recorded the highest monthly sales
-- of approximately 288.76 million.
--
-- January 2011 recorded the lowest monthly sales
-- of approximately 163.70 million.
--
-- December 2011 also recorded high sales
-- of approximately 288.08 million.
--
-- Business Insight:
-- December showed strong sales in both available years.
-- Business can consider preparing inventory and staffing
-- for this period.




-- Task 22: Monthly Sales Ranking Using DENSE_RANK()
--
-- Purpose:
-- Rank monthly sales from highest to lowest.

with monthly_sale as(
    select
    DATE_TRUNC('month',TO_DATE(date,'DD/MM/YYYY')) as sales_month,
    sum(weekly_sales::numeric) as monthly_sales
    from sales_raw
    group by sales_month
)
select
sales_month,
monthly_sales,
DENSE_RANK() over(order by monthly_sales desc)
as sales_rank
from monthly_sale
order by sales_rank;

-- Observation:
-- December 2010 ranked first with approximately
-- 288.76 million in sales.
--
-- December 2011 ranked second with approximately
-- 288.08 million in sales.
--
-- January 2011 ranked last with approximately
-- 163.70 million in sales.
--
-- Business Insight:
-- December recorded the strongest monthly sales
-- in both 2010 and 2011. Business can consider
-- preparing inventory and staffing for this period.



-- Task 23: Yearly Total Sales Analysis
--
-- Purpose:
-- Calculate total sales for each year using DATE_TRUNC.
SELECT
    DATE_TRUNC('year',TO_DATE(date, 'DD/MM/YYYY')) AS sales_year,
    SUM(weekly_sales::NUMERIC) AS yearly_sales
FROM sales_raw
GROUP BY sales_year
ORDER BY sales_year;
-- Observation:
-- 2011 recorded the highest yearly sales
-- of approximately 2.448 billion.
--
-- 2010 recorded approximately 2.289 billion.
-- 2012 recorded approximately 2.000 billion.
--
-- Business Insight:
-- 2011 generated the highest recorded annual sales.
-- However, 2010 and 2012 contain incomplete date ranges,
-- so direct annual comparisons require caution.


-- Task 24: Yearly Sales Ranking Using DENSE_RANK()
--
-- Purpose:
-- Rank yearly sales from highest to lowest.
with yearly_sale as (
    select
    DATE_TRUNC('year',TO_DATE(date,'DD/MM/YYYY')) as sales_year,
    sum(weekly_sales::numeric) as yearly_sales
    from sales_raw
    group by sales_year
)
select
sales_year,
yearly_sales,
DENSE_RANK() over(order by yearly_sales desc)
as sales_rank
from yearly_sale
order by sales_rank;
-- Observation:
-- 2011 ranked first with approximately 2.448 billion.
-- 2010 ranked second with approximately 2.289 billion.
-- 2012 ranked third with approximately 2.000 billion.
--
-- Business Insight:
-- 2011 recorded the highest yearly sales.
-- However, 2010 and 2012 have incomplete date ranges,
-- so annual comparisons require caution.



-- Task 25: Holiday vs Non-Holiday Monthly Sales
--
-- Purpose:
-- Compare monthly sales during holiday and
-- non-holiday weeks.
SELECT
    DATE_TRUNC(
        'month',
        TO_DATE(date, 'DD/MM/YYYY')
    ) AS sales_month,

    isholiday,

    SUM(weekly_sales::NUMERIC) AS total_sales

FROM sales_raw

GROUP BY sales_month, isholiday

ORDER BY sales_month, isholiday;

-- February 2010 recorded approximately 48.34 million
-- in holiday-week sales.
--
-- December 2010 recorded approximately 40.43 million
-- in holiday-week sales.
--
-- November 2011 recorded approximately 66.59 million
-- in holiday-week sales.
--
-- Business Insight:
-- Holiday-week sales contribute to monthly revenue.
-- Business can analyze holiday periods to improve
-- inventory and promotional planning.





-- PHASE 3: DATA QUALITY AUDIT
-- Task 1: Check NULL Values in Sales Table
--
-- Purpose:
-- Identify missing values in sales_raw.
--
-- Objective:
-- Check whether important sales columns contain NULLs.

SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (WHERE store IS NULL) AS null_store,

    COUNT(*) FILTER (WHERE dept IS NULL) AS null_dept,

    COUNT(*) FILTER (WHERE date IS NULL) AS null_date,

    COUNT(*) FILTER (WHERE weekly_sales IS NULL) AS null_weekly_sales,

    COUNT(*) FILTER (WHERE isholiday IS NULL) AS null_isholiday

FROM sales_raw;

-- Observation:
-- Total records: 421,570.
-- No NULL values were found in any of the five columns.
--
-- Business Insight:
-- All sales records contain values in the checked
-- columns. Further data quality checks are still needed.


-- Task 2: Check NULL Values in Stores Table
--
-- Purpose:
-- Identify missing values in stores_raw.
--
SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (WHERE store IS NULL) AS null_store,

    COUNT(*) FILTER (WHERE type IS NULL) AS null_type,

    COUNT(*) FILTER (WHERE size IS NULL) AS null_size

FROM stores_raw;
-- Observation:
-- Total records: 45.
-- No NULL values were found in store, type, or size.
--
-- Business Insight:
-- All 45 store records contain values in the checked
-- columns. Further validation is required.



-- Task 3: Check NULL Values in Features Table
--
-- Purpose:
-- Identify missing values in features_raw.
SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (WHERE store IS NULL) AS null_store,
    COUNT(*) FILTER (WHERE date IS NULL) AS null_date,
    COUNT(*) FILTER (WHERE temperature IS NULL) AS null_temperature,
    COUNT(*) FILTER (WHERE fuel_price IS NULL) AS null_fuel_price,
    COUNT(*) FILTER (WHERE markdown1 IS NULL) AS null_markdown1,
    COUNT(*) FILTER (WHERE markdown2 IS NULL) AS null_markdown2,
    COUNT(*) FILTER (WHERE markdown3 IS NULL) AS null_markdown3,
    COUNT(*) FILTER (WHERE markdown4 IS NULL) AS null_markdown4,
    COUNT(*) FILTER (WHERE markdown5 IS NULL) AS null_markdown5,
    COUNT(*) FILTER (WHERE cpi IS NULL) AS null_cpi,
    COUNT(*) FILTER (WHERE unemployment IS NULL) AS null_unemployment,
    COUNT(*) FILTER (WHERE isholiday IS NULL) AS null_isholiday

FROM features_raw;
-- Observation:
-- Total records: 8,190.
-- No NULL values were found in any of the 12 columns.
--
-- Business Insight:
-- All feature records contain non-NULL values.
-- Empty strings and invalid values will be checked
-- separately during further data quality analysis.



-- Task 4: Check Duplicate Records in Sales Table
--
-- Purpose:
-- Identify exact duplicate records in sales_raw.
SELECT
    store,
    dept,
    date,
    weekly_sales,
    isholiday,
    COUNT(*) AS duplicate_count
FROM sales_raw
GROUP BY
    store,
    dept,
    date,
    weekly_sales,
    isholiday
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;
-- Observation:
-- No exact duplicate records were found.
-- All 421,570 records have unique combinations
-- across the five checked columns.
--
-- Business Insight:
-- No exact duplicate records were identified.
-- Further data quality checks are still required.



-- Task 5: Check Duplicate Records in Stores Table
--
-- Purpose:
-- Identify exact duplicate records in stores_raw.
SELECT
    store,
    type,
    size,
    COUNT(*) AS duplicate_count
FROM stores_raw
GROUP BY
    store,
    type,
    size
HAVING COUNT(*) > 1;
-- Observation:
-- No exact duplicate records were found among
-- the 45 store records.
--
-- Business Insight:
-- No exact duplicate store records were identified.
-- Further data quality checks are still required.




-- Task 6: Check Duplicate Records in Features Table
--
-- Purpose:
-- Identify exact duplicate records in features_raw.
SELECT
    store,
    date,
    temperature,
    fuel_price,
    markdown1,
    markdown2,
    markdown3,
    markdown4,
    markdown5,
    cpi,
    unemployment,
    isholiday,
    COUNT(*) AS duplicate_count
FROM features_raw
GROUP BY
    store,
    date,
    temperature,
    fuel_price,
    markdown1,
    markdown2,
    markdown3,
    markdown4,
    markdown5,
    cpi,
    unemployment,
    isholiday
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;
-- Observation:
-- No exact duplicate records were found among
-- the 8,190 records.
--
-- Business Insight:
-- No exact duplicate feature records were identified.
-- Further data quality checks are still required.



-- Task 7: Check Empty Strings in Sales Table
--
-- Purpose:
-- Identify blank or empty string values in sales_raw.
SELECT
    COUNT(*) FILTER (WHERE TRIM(store) = '') AS empty_store,
    COUNT(*) FILTER (WHERE TRIM(dept) = '') AS empty_dept,
    COUNT(*) FILTER (WHERE TRIM(date) = '') AS empty_date,
    COUNT(*) FILTER (WHERE TRIM(weekly_sales) = '') AS empty_weekly_sales,
    COUNT(*) FILTER (WHERE TRIM(isholiday) = '') AS empty_isholiday
FROM sales_raw;

-- Observation:
-- No empty strings were found in any of the five columns.
--
-- Business Insight:
-- All five columns contain non-empty values.
-- Further validation is required to identify
-- invalid or incorrectly formatted values.



-- Task 8: Check Empty Strings in Stores Table
--
-- Purpose:
-- Identify blank or empty string values in stores_raw.
SELECT
    COUNT(*) FILTER (WHERE TRIM(store) = '') AS empty_store,
    COUNT(*) FILTER (WHERE TRIM(type) = '') AS empty_type,
    COUNT(*) FILTER (WHERE TRIM(size) = '') AS empty_size
FROM stores_raw;
-- Observation:
-- No empty strings were found in any of the three columns.
--
-- Business Insight:
-- All store records contain non-empty values.
-- Further validation is required.



-- Task 9: Check Empty Strings in Features Table
--
-- Purpose:
-- Identify blank or empty string values in features_raw.
SELECT
    COUNT(*) FILTER (WHERE TRIM(store) = '') AS empty_store,
    COUNT(*) FILTER (WHERE TRIM(date) = '') AS empty_date,
    COUNT(*) FILTER (WHERE TRIM(temperature) = '') AS empty_temperature,
    COUNT(*) FILTER (WHERE TRIM(fuel_price) = '') AS empty_fuel_price,
    COUNT(*) FILTER (WHERE TRIM(markdown1) = '') AS empty_markdown1,
    COUNT(*) FILTER (WHERE TRIM(markdown2) = '') AS empty_markdown2,
    COUNT(*) FILTER (WHERE TRIM(markdown3) = '') AS empty_markdown3,
    COUNT(*) FILTER (WHERE TRIM(markdown4) = '') AS empty_markdown4,
    COUNT(*) FILTER (WHERE TRIM(markdown5) = '') AS empty_markdown5,
    COUNT(*) FILTER (WHERE TRIM(cpi) = '') AS empty_cpi,
    COUNT(*) FILTER (WHERE TRIM(unemployment) = '') AS empty_unemployment,
    COUNT(*) FILTER (WHERE TRIM(isholiday) = '') AS empty_isholiday
FROM features_raw;

-- Observation:
-- No empty strings were found in any of the 12 columns.
--
-- Business Insight:
-- All feature columns contain non-empty values.
-- Further validation is required to identify invalid data.



-- Task 10: Check Invalid Date Formats in Sales Table
--
-- Purpose:
-- Identify dates that do not follow DD/MM/YYYY format.
SELECT
    COUNT(*) AS invalid_date_records
FROM sales_raw
WHERE
    date !~ '^[0-9]{2}/[0-9]{2}/[0-9]{4}$';

-- Observation:
-- No records were found with an invalid date format.
--
-- Business Insight:
-- All sales dates follow the expected date format.
-- Actual calendar date validity will be checked separately.



-- Task 11: Check Invalid Date Formats in Features Table
--
-- Purpose:
-- Identify dates that do not follow DD/MM/YYYY format.
SELECT
    COUNT(*) AS invalid_date_records
FROM features_raw
WHERE
    date !~ '^[0-9]{2}/[0-9]{2}/[0-9]{4}$';

-- Observation:
-- No records were found with an invalid date format.
--
-- Business Insight:
-- All feature dates follow the expected date format.
-- Actual calendar date validity will be checked separately.


-- Task 12: Check Invalid Calendar Dates in Sales Table
--
-- Purpose:
-- Identify dates that are not valid calendar dates.
SELECT
    COUNT(*) AS invalid_calendar_dates
FROM sales_raw
WHERE NOT pg_input_is_valid(
    SUBSTRING(date, 7, 4) || '-' ||
    SUBSTRING(date, 4, 2) || '-' ||
    SUBSTRING(date, 1, 2),
    'date'
);
-- Observation:
-- No invalid calendar dates were found.
--
-- Business Insight:
-- All sales records contain valid calendar dates.
-- No date correction is required based on this check.




-- Task 13: Check Invalid Calendar Dates in Features Table
--
-- Purpose:
-- Identify dates that are not valid calendar dates.
select
count(*) as invalid_calender_dates
from features_raw
where not pg_input_is_valid(
    SUBSTRING(date,7,4)|| '-' ||
    SUBSTRING(date,4,2)|| '-' ||
    SUBSTRING(date,1,2),
    'date'
);
-- Observation:
-- No invalid calendar dates were found in features_raw.
--
-- Business Insight:
-- All feature records contain valid calendar dates.
-- No date correction is required based on this check.



-- Task 14: Check Invalid Numeric Values in Sales Table
--
-- Purpose:
-- Identify non-numeric values in weekly_sales.
select
count(*) as invalid_weekly_sales
from sales_raw
where not pg_input_is_valid(
    weekly_sales,
    'numeric'
);
-- Observation:
-- No invalid numeric values were found.
-- All 421,570 records contain valid numeric values.
--
-- Business Insight:
-- The weekly_sales column can be converted to NUMERIC
-- without encountering non-numeric values.



-- Task 15: Check Invalid Numeric Values in Stores Table
--
-- Purpose:
-- Identify non-numeric values in the size column.
select
count(*) as invalid_stpre_sizes
from stores_raw
where not pg_input_is_valid(
    size,
    'numeric'
);
-- Observation:
-- No invalid numeric values were found in store sizes.
--
-- Business Insight:
-- All store size values can be converted to NUMERIC
-- without encountering non-numeric values.




-- Task 16: Check Invalid Numeric Values in Features Table
--
-- Purpose:
-- Identify non-numeric values in numeric columns
-- of features_raw.
SELECT
    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(temperature, 'numeric')
    ) AS invalid_temperature,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(fuel_price, 'numeric')
    ) AS invalid_fuel_price,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(markdown1, 'numeric')
    ) AS invalid_markdown1,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(markdown2, 'numeric')
    ) AS invalid_markdown2,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(markdown3, 'numeric')
    ) AS invalid_markdown3,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(markdown4, 'numeric')
    ) AS invalid_markdown4,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(markdown5, 'numeric')
    ) AS invalid_markdown5,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(cpi, 'numeric')
    ) AS invalid_cpi,

    COUNT(*) FILTER (
        WHERE NOT pg_input_is_valid(unemployment, 'numeric')
    ) AS invalid_unemployment

FROM features_raw;

-- Observation:
-- Temperature and fuel_price have no invalid values.
-- Markdown 1–5 contain several invalid values.
-- CPI and unemployment each contain 585 invalid values.
--
-- Business Insight:
-- Markdown, CPI, and unemployment columns require
-- further investigation before data cleaning.



-- Task 17: Investigate Invalid Values in Markdown1
--
-- Purpose:
-- Identify the actual non-numeric values in markdown1.
SELECT
    markdown1,
    COUNT(*) AS total_records
FROM features_raw
WHERE NOT pg_input_is_valid(markdown1, 'numeric')
GROUP BY markdown1
ORDER BY total_records DESC;

-- Observation:
-- The markdown1 column contains 4,158 records
-- with the value 'NA'.
--
-- Business Insight:
-- These records have unavailable Markdown1 information.
-- The 'NA' values should be handled appropriately
-- during the data cleaning phase.



-- Task 18: Investigate Invalid Values in Markdown Columns
--
-- Purpose:
-- Identify non-numeric values in all five Markdown columns.
SELECT
    column_name,
    invalid_value,
    COUNT(*) AS total_records
FROM (
    SELECT 'markdown1' AS column_name, markdown1 AS invalid_value
    FROM features_raw
    WHERE NOT pg_input_is_valid(markdown1, 'numeric')

    UNION ALL

    SELECT 'markdown2', markdown2
    FROM features_raw
    WHERE NOT pg_input_is_valid(markdown2, 'numeric')

    UNION ALL

    SELECT 'markdown3', markdown3
    FROM features_raw
    WHERE NOT pg_input_is_valid(markdown3, 'numeric')

    UNION ALL

    SELECT 'markdown4', markdown4
    FROM features_raw
    WHERE NOT pg_input_is_valid(markdown4, 'numeric')

    UNION ALL

    SELECT 'markdown5', markdown5
    FROM features_raw
    WHERE NOT pg_input_is_valid(markdown5, 'numeric')
) AS invalid_data
GROUP BY column_name, invalid_value
ORDER BY column_name, total_records DESC;

-- Observation:
-- All five Markdown columns contain 'NA' as an invalid
-- numeric value.
--
-- markdown1: 4,158 records
-- markdown2: 5,269 records
-- markdown3: 4,577 records
-- markdown4: 4,726 records
-- markdown5: 4,140 records
--
-- Business Insight:
-- Markdown information is unavailable in several records.
-- These values require appropriate handling during cleaning.



-- Task 19: Investigate Invalid Values in CPI and Unemployment
--
-- Purpose:
-- Identify actual non-numeric values in CPI and
-- Unemployment columns.
SELECT
    column_name,
    invalid_value,
    COUNT(*) AS total_records
FROM (
    SELECT 'cpi' AS column_name, cpi AS invalid_value
    FROM features_raw
    WHERE NOT pg_input_is_valid(cpi, 'numeric')

    UNION ALL

    SELECT 'unemployment', unemployment
    FROM features_raw
    WHERE NOT pg_input_is_valid(unemployment, 'numeric')
) AS invalid_data
GROUP BY column_name, invalid_value
ORDER BY column_name, total_records DESC;

-- Observation:
-- CPI contains 585 records with 'NA'.
-- Unemployment contains 585 records with 'NA'.
--
-- Business Insight:
-- Economic information is unavailable in some records.
-- These missing values require appropriate handling
-- during the data cleaning phase.



-- Task 20: Check Negative and Zero Sales
--
-- Purpose:
-- Identify negative and zero values in weekly_sales.
select
'negative_sales' as sales_type,
count(*) as negative_values
from sales_raw
where weekly_sales::numeric < 0

union all

select
'zero_sales' as sales_type,
count(*) as zero_values
from sales_raw
where weekly_sales::numeric = 0;

-- Observation:
-- Negative sales records: 1,285
-- Zero sales records: 73
--
-- Business Insight:
-- Negative sales may represent returns or sales adjustments.
-- Zero sales records indicate no net sales for those entries.
-- These records require investigation before cleaning.



-- Task 21: Check Negative and Zero Store Sizes
--
-- Purpose:
-- Identify negative and zero values in store size.
SELECT
    'Negative Size' AS size_type,
    COUNT(*) AS total_records
FROM stores_raw
WHERE size::NUMERIC < 0

UNION ALL

SELECT
    'Zero Size',
    COUNT(*)
FROM stores_raw
WHERE size::NUMERIC = 0;

-- Observation:
-- Negative size records: 0
-- Zero size records: 0
--
-- Business Insight:
-- All stores have positive size values.
-- No negative or zero size issue was identified.




-- Task 22: Check Negative and Zero Values in Features
--
-- Purpose:
-- Identify negative and zero values in numeric columns
-- of features_raw.
SELECT
    column_name,
    COUNT(*) FILTER (WHERE value < 0) AS negative_values,
    COUNT(*) FILTER (WHERE value = 0) AS zero_values
FROM (
    SELECT 'temperature' AS column_name, temperature::NUMERIC AS value
    FROM features_raw
    WHERE pg_input_is_valid(temperature, 'numeric')

    UNION ALL

    SELECT 'fuel_price', fuel_price::NUMERIC
    FROM features_raw
    WHERE pg_input_is_valid(fuel_price, 'numeric')

    UNION ALL

    SELECT 'markdown1', markdown1::NUMERIC
    FROM features_raw
    WHERE pg_input_is_valid(markdown1, 'numeric')

    UNION ALL

    SELECT 'markdown2', markdown2::NUMERIC
    FROM features_raw
    WHERE pg_input_is_valid(markdown2, 'numeric')

    UNION ALL

    SELECT 'markdown3', markdown3::NUMERIC
    FROM features_raw
    WHERE pg_input_is_valid(markdown3, 'numeric')

    UNION ALL

    SELECT 'markdown4', markdown4::NUMERIC
    FROM features_raw
    WHERE pg_input_is_valid(markdown4, 'numeric')

    UNION ALL

    SELECT 'markdown5', markdown5::NUMERIC
    FROM features_raw
    WHERE pg_input_is_valid(markdown5, 'numeric')

    UNION ALL

    SELECT 'cpi', cpi::NUMERIC
    FROM features_raw
    WHERE pg_input_is_valid(cpi, 'numeric')

    UNION ALL

    SELECT 'unemployment', unemployment::NUMERIC
    FROM features_raw
    WHERE pg_input_is_valid(unemployment, 'numeric')
) AS numeric_data
GROUP BY column_name
ORDER BY column_name;

-- Observation:
-- CPI, fuel_price and unemployment have no negative
-- or zero values.
--
-- Markdown1: 4 negative values
-- Markdown2: 25 negative, 3 zero values
-- Markdown3: 13 negative, 1 zero value
-- Markdown4: No negative or zero values
-- Markdown5: 2 negative values
-- Temperature: 4 negative values
--
-- Business Insight:
-- Negative temperatures may be valid weather readings.
-- Negative Markdown values require further investigation.
-- No automatic deletion or replacement is recommended
-- before understanding their meaning.



-- Task 23: Investigate Negative Markdown Values
--
-- Purpose:
-- Identify actual negative values in Markdown columns.
SELECT
    column_name,
    negative_value,
    COUNT(*) AS total_records
FROM (
    SELECT 'markdown1' AS column_name, markdown1::NUMERIC AS negative_value
    FROM features_raw
    WHERE pg_input_is_valid(markdown1, 'numeric')
      AND markdown1::NUMERIC < 0

    UNION ALL

    SELECT 'markdown2', markdown2::NUMERIC
    FROM features_raw
    WHERE pg_input_is_valid(markdown2, 'numeric')
      AND markdown2::NUMERIC < 0

    UNION ALL

    SELECT 'markdown3', markdown3::NUMERIC
    FROM features_raw
    WHERE pg_input_is_valid(markdown3, 'numeric')
      AND markdown3::NUMERIC < 0

    UNION ALL

    SELECT 'markdown5', markdown5::NUMERIC
    FROM features_raw
    WHERE pg_input_is_valid(markdown5, 'numeric')
      AND markdown5::NUMERIC < 0
) AS negative_data
GROUP BY column_name, negative_value
ORDER BY column_name, negative_value;

-- Observation:
-- Markdown1: 4 negative records
-- Markdown2: 28 negative records
-- Markdown3: 13 negative records
-- Markdown5: 2 negative records
--
-- Total negative records: 47
--
-- Markdown2 contains one repeated negative value (-10.5).
--
-- Business Insight:
-- Negative Markdown values require further investigation.
-- They should not automatically be treated as invalid data
-- or replaced with zero.



-- Task 24: Investigate Zero Markdown Values
--
-- Purpose:
-- Identify zero values in Markdown columns.
SELECT
    column_name,
    COUNT(*) AS zero_records
FROM (
    SELECT 'markdown2' AS column_name
    FROM features_raw
    WHERE pg_input_is_valid(markdown2, 'numeric')
      AND markdown2::NUMERIC = 0

    UNION ALL

    SELECT 'markdown3'
    FROM features_raw
    WHERE pg_input_is_valid(markdown3, 'numeric')
      AND markdown3::NUMERIC = 0
) AS zero_data
GROUP BY column_name
ORDER BY column_name;


-- Observation:
-- Markdown2 contains 3 zero records.
-- Markdown3 contains 1 zero record.
--
-- Total zero records: 4
--
-- Business Insight:
-- Zero Markdown values may represent records
-- without any Markdown adjustment.
-- These values should be retained unless further
-- investigation identifies a data quality issue.



-- Task 25: Check Holiday Flag Consistency
--
-- Purpose:
-- Verify holiday flag values in sales_raw and features_raw.
SELECT
    'sales_raw' AS table_name,
    isholiday,
    COUNT(*) AS total_records
FROM sales_raw
GROUP BY isholiday

UNION ALL

SELECT
    'features_raw',
    isholiday,
    COUNT(*)
FROM features_raw
GROUP BY isholiday

ORDER BY table_name, isholiday;

-- Observation:
-- sales_raw:
-- FALSE: 391,909
-- TRUE: 29,661
--
-- features_raw:
-- FALSE: 7,605
-- TRUE: 585
--
-- Only TRUE and FALSE values were found in both tables.
--
-- Business Insight:
-- Holiday flags follow a consistent format in both tables.
-- No unexpected holiday flag values were identified.



-- Task 26: Check Store Consistency
--
-- Purpose:
-- Verify that all store IDs in sales_raw
-- exist in stores_raw.
SELECT DISTINCT
    s.store
FROM sales_raw s
LEFT JOIN stores_raw st
    ON s.store = st.store
WHERE st.store IS NULL;

-- Observation:
-- No unmatched store IDs were found.
--
-- Business Insight:
-- All sales records reference valid stores.
-- Store ID consistency is maintained between both tables.




-- Task 27: Check Missing Department IDs
--
-- Purpose:
-- Identify NULL or empty department IDs in sales_raw.
SELECT DISTINCT
    dept
FROM sales_raw
WHERE dept IS NULL
   OR TRIM(dept) = '';

-- Observation:
-- No NULL or empty department IDs were found.
--
-- Business Insight:
-- All sales records contain a department ID.
-- No missing department ID issue was identified.




-- PHASE 3: FINAL DATA QUALITY SUMMARY
-- Purpose:
-- Summarize the data quality issues identified
-- during the audit of all three raw tables.
--
-- 1. NULL VALUES:
-- No NULL values were found in sales_raw,
-- stores_raw, or features_raw.
--
-- 2. DUPLICATE RECORDS:
-- No exact duplicate records were identified
-- in any of the three raw tables.
--
-- 3. EMPTY STRINGS:
-- No empty string values were found.
--
-- 4. DATE VALIDATION:
-- No invalid date formats or calendar dates
-- were identified in sales_raw or features_raw.
--
-- 5. NUMERIC VALIDATION:
-- weekly_sales and store size contained no
-- invalid numeric values.
--
-- Temperature and fuel_price contained no
-- invalid numeric values.
--
-- Markdown1-5, CPI and unemployment contained
-- 'NA' values that require cleaning.
--
-- 6. NEGATIVE AND ZERO VALUES:
-- Negative sales records: 1,285
-- Zero sales records: 73
--
-- Negative and zero store sizes: 0
--
-- Negative Markdown records: 47
-- Zero Markdown records: 4
--
-- Negative temperature records: 4
--
-- 7. HOLIDAY FLAG:
-- Only TRUE and FALSE values were found
-- in both sales_raw and features_raw.
--
-- 8. STORE AND DEPARTMENT CHECKS:
-- No unmatched store IDs were found.
-- No NULL or empty department IDs were found.
--
-- FINAL CONCLUSION:
-- The raw dataset contains mostly consistent
-- data, but several missing 'NA' values and
-- negative or zero values require appropriate
-- handling or further investigation.
--
-- The original raw tables will be preserved.
-- Data cleaning and transformation will be
-- performed separately in Phase 4.




-- PHASE 4: DATA CLEANING & TRANSFORMATION

-- Task 1: Create Cleaned Tables
--
-- Purpose:
-- Create separate empty tables for data cleaning
-- while preserving the original raw tables.


CREATE TABLE sales_cleaned
(LIKE sales_raw);

CREATE TABLE stores_cleaned
(LIKE stores_raw);

CREATE TABLE features_cleaned
(LIKE features_raw);

-- Observation:
-- Successfully created:
-- 1. sales_cleaned
-- 2. stores_cleaned
-- 3. features_cleaned
--
-- Business Insight:
-- Separate cleaned tables allow data transformation
-- without modifying the original raw dataset.


SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_name IN (
    'sales_cleaned',
    'stores_cleaned',
    'features_cleaned'
)
ORDER BY table_name;




-- Task 2: Convert Data Types in sales_cleaned
--
-- Purpose:
-- Convert columns into appropriate data types
-- for accurate analysis.
ALTER TABLE sales_cleaned
    ALTER COLUMN store TYPE INTEGER USING store::INTEGER,
    ALTER COLUMN dept TYPE INTEGER USING dept::INTEGER,
    ALTER COLUMN date TYPE DATE
        USING TO_DATE(date, 'DD/MM/YYYY'),
    ALTER COLUMN weekly_sales TYPE NUMERIC
        USING weekly_sales::NUMERIC,
    ALTER COLUMN isholiday TYPE BOOLEAN
        USING isholiday::BOOLEAN;



SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'sales_cleaned'
ORDER BY ordinal_position;


-- Observation:
-- store       -> INTEGER
-- dept        -> INTEGER
-- date        -> DATE
-- weekly_sales -> NUMERIC
-- isholiday   -> BOOLEAN
--
-- Verification:
-- All five column data types were successfully verified.
--
-- Business Insight:
-- Correct data types make the dataset ready for
-- reliable calculations, filtering and analysis.



-- Task 3: Convert Data Types in stores_cleaned
--
-- Purpose:
-- Convert store identifiers and store size
-- into appropriate numeric data types.
ALTER TABLE stores_cleaned
    ALTER COLUMN store TYPE INTEGER
        USING store::INTEGER,
    ALTER COLUMN size TYPE INTEGER
        USING size::INTEGER;


SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'stores_cleaned'
ORDER BY ordinal_position;
-- Observation:
-- store -> INTEGER
-- type  -> TEXT
-- size  -> INTEGER
--
-- Verification:
-- All three column data types were successfully verified.
--
-- Business Insight:
-- Correct data types allow accurate store-level
-- grouping, filtering and size-based analysis.


-- Task 4 & 5: Convert Data Types in features_cleaned
--
-- Purpose:
-- Convert feature columns into appropriate data types.
ALTER TABLE features_cleaned
    ALTER COLUMN store TYPE INTEGER
        USING store::INTEGER,
    ALTER COLUMN date TYPE DATE
        USING TO_DATE(date, 'DD/MM/YYYY'),
    ALTER COLUMN temperature TYPE NUMERIC
        USING temperature::NUMERIC,
    ALTER COLUMN fuel_price TYPE NUMERIC
        USING fuel_price::NUMERIC;


ALTER TABLE features_cleaned
    ALTER COLUMN markdown1 TYPE NUMERIC
        USING NULLIF(markdown1, 'NA')::NUMERIC,
    ALTER COLUMN markdown2 TYPE NUMERIC
        USING NULLIF(markdown2, 'NA')::NUMERIC,
    ALTER COLUMN markdown3 TYPE NUMERIC
        USING NULLIF(markdown3, 'NA')::NUMERIC,
    ALTER COLUMN markdown4 TYPE NUMERIC
        USING NULLIF(markdown4, 'NA')::NUMERIC,
    ALTER COLUMN markdown5 TYPE NUMERIC
        USING NULLIF(markdown5, 'NA')::NUMERIC,
    ALTER COLUMN cpi TYPE NUMERIC
        USING NULLIF(cpi, 'NA')::NUMERIC,
    ALTER COLUMN unemployment TYPE NUMERIC
        USING NULLIF(unemployment, 'NA')::NUMERIC;



ALTER TABLE features_cleaned
    ALTER COLUMN isholiday TYPE BOOLEAN
    USING isholiday::BOOLEAN;


SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'features_cleaned'

-- Observation:
-- store -> INTEGER
-- date -> DATE
-- temperature, fuel_price -> NUMERIC
-- markdown1 to markdown5 -> NUMERIC
-- cpi, unemployment -> NUMERIC
-- isholiday -> BOOLEAN
--
-- NA Handling:
-- NULLIF() was used to convert 'NA' text values
-- into SQL NULL before numeric conversion.
--
-- Verification:
-- All 12 column data types were successfully verified.
--
-- Business Insight:
-- Proper data types prepare the features dataset
-- for accurate sales and holiday analysis.



-- Task 6: Insert Raw Data into Cleaned Tables
--
-- Purpose:
-- Transfer records from raw tables into cleaned tables
-- while converting values into appropriate data types.
INSERT INTO sales_cleaned (
    store,
    dept,
    date,
    weekly_sales,
    isholiday
)
SELECT
    store::INTEGER,
    dept::INTEGER,
    TO_DATE(date, 'DD/MM/YYYY'),
    weekly_sales::NUMERIC,
    isholiday::BOOLEAN
FROM sales_raw;




INSERT INTO stores_cleaned (
    store,
    type,
    size
)
SELECT
    store::INTEGER,
    type,
    size::INTEGER
FROM stores_raw;





INSERT INTO features_cleaned (
    store,
    date,
    temperature,
    fuel_price,
    markdown1,
    markdown2,
    markdown3,
    markdown4,
    markdown5,
    cpi,
    unemployment,
    isholiday
)
SELECT
    store::INTEGER,
    TO_DATE(date, 'DD/MM/YYYY'),
    temperature::NUMERIC,
    fuel_price::NUMERIC,
    NULLIF(markdown1, 'NA')::NUMERIC,
    NULLIF(markdown2, 'NA')::NUMERIC,
    NULLIF(markdown3, 'NA')::NUMERIC,
    NULLIF(markdown4, 'NA')::NUMERIC,
    NULLIF(markdown5, 'NA')::NUMERIC,
    NULLIF(cpi, 'NA')::NUMERIC,
    NULLIF(unemployment, 'NA')::NUMERIC,
    isholiday::BOOLEAN
FROM features_raw;

-- Observation:
-- sales_cleaned   -> 421,570 records
-- stores_cleaned  -> 45 records
-- features_cleaned -> 8,190 records
--
-- NA Handling:
-- NULLIF() was used to convert 'NA' values into SQL NULL
-- during features data insertion.
--
-- Business Insight:
-- Separate cleaned tables preserve the original raw data
-- and provide structured datasets for further analysis.



-- Task 7: Verify Record Counts
--
-- Purpose:
-- Compare raw and cleaned table record counts.

SELECT 'sales_raw' AS table_name, COUNT(*) AS total_records
FROM sales_raw

UNION ALL

SELECT 'sales_cleaned', COUNT(*)
FROM sales_cleaned

UNION ALL

SELECT 'stores_raw', COUNT(*)
FROM stores_raw

UNION ALL

SELECT 'stores_cleaned', COUNT(*)
FROM stores_cleaned

UNION ALL

SELECT 'features_raw', COUNT(*)
FROM features_raw

UNION ALL

SELECT 'features_cleaned', COUNT(*)
FROM features_cleaned;

-- Observation:
-- Sales:   421,570 = 421,570
-- Stores:  45 = 45
-- Features: 8,190 = 8,190
--
-- Result:
-- All raw and cleaned table record counts match.
-- No records were lost during data transfer.


-- Task 7: Verify NULL Values in features_cleaned
--
-- Purpose:
-- Verify that original 'NA' values were correctly
-- converted into SQL NULL during data insertion.
SELECT
    COUNT(*) FILTER (WHERE markdown1 IS NULL) AS markdown1_nulls,
    COUNT(*) FILTER (WHERE markdown2 IS NULL) AS markdown2_nulls,
    COUNT(*) FILTER (WHERE markdown3 IS NULL) AS markdown3_nulls,
    COUNT(*) FILTER (WHERE markdown4 IS NULL) AS markdown4_nulls,
    COUNT(*) FILTER (WHERE markdown5 IS NULL) AS markdown5_nulls,
    COUNT(*) FILTER (WHERE cpi IS NULL) AS cpi_nulls,
    COUNT(*) FILTER (WHERE unemployment IS NULL) AS unemployment_nulls
FROM features_cleaned;

-- Observation:
-- markdown1    -> 4,158 NULL
-- markdown2    -> 5,269 NULL
-- markdown3    -> 4,577 NULL
-- markdown4    -> 4,726 NULL
-- markdown5    -> 4,140 NULL
-- cpi          -> 585 NULL
-- unemployment -> 585 NULL
--
-- Result:
-- All NULL counts match the original NA counts
-- identified during Phase 3.
--
-- Business Insight:
-- Missing values are preserved as NULL rather than
-- replacing them with zero, avoiding misleading
-- calculations during business analysis.



-- Task 8: Verify NULL Values in sales_cleaned
--
-- Purpose:
-- Check whether any unexpected NULL values exist
-- in the cleaned sales dataset.
SELECT
    COUNT(*) FILTER (WHERE store IS NULL) AS store_nulls,
    COUNT(*) FILTER (WHERE dept IS NULL) AS dept_nulls,
    COUNT(*) FILTER (WHERE date IS NULL) AS date_nulls,
    COUNT(*) FILTER (WHERE weekly_sales IS NULL) AS weekly_sales_nulls,
    COUNT(*) FILTER (WHERE isholiday IS NULL) AS isholiday_nulls
FROM sales_cleaned;

-- Observation:
-- store        -> 0 NULL
-- dept         -> 0 NULL
-- date         -> 0 NULL
-- weekly_sales -> 0 NULL
-- isholiday    -> 0 NULL
--
-- Result:
-- No NULL values were found in sales_cleaned.
--
-- Business Insight:
-- Complete sales records support reliable
-- sales performance analysis.



-- Task 8: Verify NULL Values in stores_cleaned
--
-- Purpose:
-- Check for missing values in the cleaned stores dataset.
SELECT
    COUNT(*) FILTER (WHERE store IS NULL) AS store_nulls,
    COUNT(*) FILTER (WHERE type IS NULL) AS type_nulls,
    COUNT(*) FILTER (WHERE size IS NULL) AS size_nulls
FROM stores_cleaned;

-- Observation:
-- store -> 0 NULL
-- type  -> 0 NULL
-- size  -> 0 NULL
--
-- Result:
-- No NULL values were found in stores_cleaned.
--
-- Business Insight:
-- Complete store information supports reliable
-- store-level comparisons and analysis.




-- Task 8: Verify NULL Values in features_cleaned
--
-- Purpose:
-- Check missing values in required feature columns.
SELECT
    COUNT(*) FILTER (WHERE store IS NULL) AS store_nulls,
    COUNT(*) FILTER (WHERE date IS NULL) AS date_nulls,
    COUNT(*) FILTER (WHERE temperature IS NULL) AS temperature_nulls,
    COUNT(*) FILTER (WHERE fuel_price IS NULL) AS fuel_price_nulls,
    COUNT(*) FILTER (WHERE isholiday IS NULL) AS isholiday_nulls
FROM features_cleaned;

-- Observation:
-- store       -> 0 NULL
-- date        -> 0 NULL
-- temperature -> 0 NULL
-- fuel_price  -> 0 NULL
-- isholiday   -> 0 NULL
--
-- Result:
-- No unexpected NULL values were found.
-- Expected NULL values in markdown, cpi and
-- unemployment columns were verified separately.
--
-- Business Insight:
-- Complete store, date, temperature and holiday
-- information supports reliable feature analysis.


-- Task 9: Review Negative and Zero Sales
--
-- Purpose:
-- Review negative, zero and positive weekly sales
-- in the cleaned sales dataset.
SELECT
    COUNT(*) FILTER (
        WHERE weekly_sales < 0
    ) AS negative_sales,

    COUNT(*) FILTER (
        WHERE weekly_sales = 0
    ) AS zero_sales,

    COUNT(*) FILTER (
        WHERE weekly_sales > 0
    ) AS positive_sales

FROM sales_cleaned;

-- Observation:
-- Negative sales -> 1,285
-- Zero sales     -> 73
-- Positive sales -> 420,212
--
-- Result:
-- Counts match the original raw dataset.
-- No negative or zero sales records were deleted.
--
-- Business Insight:
-- Negative sales may represent returns, refunds or
-- adjustments. These records should be investigated
-- before deciding whether to exclude them from analysis.



-- Task 9: Review Negative Values in Features
--
-- Purpose:
-- Identify negative values in temperature and
-- markdown columns of features_cleaned.
SELECT
    COUNT(*) FILTER (WHERE temperature < 0) AS negative_temperature,
    COUNT(*) FILTER (WHERE markdown1 < 0) AS negative_markdown1,
    COUNT(*) FILTER (WHERE markdown2 < 0) AS negative_markdown2,
    COUNT(*) FILTER (WHERE markdown3 < 0) AS negative_markdown3,
    COUNT(*) FILTER (WHERE markdown4 < 0) AS negative_markdown4,
    COUNT(*) FILTER (WHERE markdown5 < 0) AS negative_markdown5
FROM features_cleaned;

-- Observation:
-- Negative temperature -> 4
-- Negative markdown1   -> 4
-- Negative markdown2   -> 25
-- Negative markdown3   -> 13
-- Negative markdown4   -> 0
-- Negative markdown5   -> 2
--
-- Result:
-- Negative values were preserved because they
-- cannot automatically be classified as errors.
--
-- Business Insight:
-- Negative temperature can represent cold weather.
-- Negative markdown values require further business
-- context before any correction or removal.



-- Task 10: Final Date Range Verification
--
-- Purpose:
-- Verify the date range and total records in sales_cleaned.
SELECT
    MIN(date) AS earliest_date,
    MAX(date) AS latest_date,
    COUNT(*) AS total_records
FROM sales_cleaned;


-- Observation:
-- Earliest date  -> 2010-02-05
-- Latest date    -> 2012-10-26
-- Total records  -> 421,570
--
-- Result:
-- Date range matches the original raw dataset.
--
-- Business Insight:
-- The cleaned sales dataset covers the same
-- historical period as the original dataset.



-- Task 10: Verify Date Range in features_cleaned
--
-- Purpose:
-- Verify date coverage and total records in the
-- cleaned features dataset.
SELECT
    MIN(date) AS earliest_date,
    MAX(date) AS latest_date,
    COUNT(*) AS total_records
FROM features_cleaned;

-- Observation:
-- Earliest date -> 2010-02-05
-- Latest date   -> 2013-07-26
-- Total records -> 8,190
--
-- Result:
-- Features dataset date range extends beyond
-- the sales dataset date range.
--
-- Business Insight:
-- Different date coverage should be considered
-- when joining sales and features datasets.



-- Task 10: Final Store Dataset Verification
--
-- Purpose:
-- Verify store records, unique store IDs and store sizes.
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT store) AS unique_stores,
    MIN(size) AS smallest_store_size,
    MAX(size) AS largest_store_size
FROM stores_cleaned;

-- Observation:
-- Total records       -> 45
-- Unique stores       -> 45
-- Smallest store size -> 34,875
-- Largest store size  -> 219,622
--
-- Result:
-- All 45 store records represent unique stores.
--
-- Business Insight:
-- Store size information can support comparisons
-- between store size and sales performance.



-- PHASE 5: BUSINESS DATA ANALYSIS
-- Task 1: Overall Sales Performance

SELECT
    SUM(weekly_sales) AS total_sales,
    ROUND(AVG(weekly_sales), 2) AS average_weekly_sales,
    MAX(weekly_sales) AS highest_weekly_sales,
    MIN(weekly_sales) AS lowest_weekly_sales
FROM sales_cleaned;

--Business Insights:
--1. Total recorded sales were approximately 6.74 billion.
--2. Average weekly sales per Store-Department record were 15,981.26.
--3. The highest recorded weekly sales value was 693,099.36.
--4. The lowest recorded weekly sales value was -4,988.94.
--5. Negative sales values were retained during data cleaning
-- because they may represent returns or business adjustments.



--Task 2: Store-wise Sales Performance

SELECT
    store,
    ROUND(SUM(weekly_sales), 2) AS total_sales
FROM sales_cleaned
GROUP BY store
ORDER BY total_sales DESC;

--Business Insights:
--1. Store 20 generated the highest total sales of 301.4 million.
--2. Store 4 ranked second with approximately 299.54 million.
--3. Store 33 generated the lowest total sales of 37.16 million.
--4. Significant sales differences exist among the 45 stores.
--5. Store size and store type analysis may help explain
-- differences in store performance.



--Task 3: Department-wise Sales Performance

SELECT
    dept,
    ROUND(SUM(weekly_sales), 2) AS total_sales
FROM sales_cleaned
GROUP BY dept
ORDER BY total_sales DESC
LIMIT 10;

--Business Insights:
--1. Department 92 generated the highest sales of 483.94 million.
--2. Department 95 ranked second with 449.32 million.
--3. Department 38 ranked third with 393.12 million.
--4. The top three departments generated approximately
--  1.326 billion in combined sales.
--5. Department names are not available in the dataset,
--  so departments are identified by their IDs.



--Task 4: Store Type Sales Analysis
SELECT
    st.type,
    ROUND(SUM(s.weekly_sales), 2) AS total_sales
FROM sales_cleaned AS s
JOIN stores_cleaned AS st
    ON s.store = st.store
GROUP BY st.type
ORDER BY total_sales DESC;

--Business Insights:
--1. Store Type A generated the highest total sales of 4.33 billion.
--2. Store Type B generated approximately 2.00 billion.
--3. Store Type C generated approximately 405.50 million.
--4. Store Type A contributed the largest share of total sales.
--5. Total sales should also be interpreted alongside the
-- number of stores in each type.


--Task 5: Holiday vs Non-Holiday Sales Analysis

SELECT
    isholiday,
    COUNT(*) AS total_records,
    ROUND(SUM(weekly_sales), 2) AS total_sales,
    ROUND(AVG(weekly_sales), 2) AS average_sales
FROM sales_cleaned
GROUP BY isholiday
ORDER BY isholiday;

--Business Insights:
--1. Holiday records had average sales of 17,035.82.
--2. Non-holiday records had average sales of 15,901.45.
--3. Holiday average sales were approximately 7.13% higher.
--4. Non-holiday total sales were higher because there were
-- significantly more non-holiday records.
--5. Holiday periods may provide opportunities for increased sales.



--Task 6: Monthly Sales Trend Analysis
SELECT
    EXTRACT(MONTH FROM date) AS month_number,
    TO_CHAR(date, 'Month') AS month_name,
    ROUND(SUM(weekly_sales), 2) AS total_sales
FROM sales_cleaned
GROUP BY
    EXTRACT(MONTH FROM date),
    TO_CHAR(date, 'Month')
ORDER BY month_number;

--Business Insights:
--1. July generated the highest combined monthly sales
--  of approximately 650.00 million.
--2. April ranked second with approximately 646.86 million.
--3. January recorded the lowest combined sales
--  of approximately 332.60 million.
--4. November recorded approximately 413.02 million.
--5. Monthly sales patterns may help with business planning
--  and seasonal sales analysis.
--6. Sales from the same calendar month across all available
--  years were combined in this analysis.


--Task 7: Yearly Sales Performance

SELECT
    EXTRACT(YEAR FROM date) AS sales_year,
    ROUND(SUM(weekly_sales), 2) AS total_sales
FROM sales_cleaned
GROUP BY EXTRACT(YEAR FROM date)
ORDER BY sales_year;

--Business Insights:
--1. 2011 recorded the highest total sales of approximately
--  2.448 billion.
--2. 2010 recorded approximately 2.289 billion in sales.
--3. 2012 recorded approximately 2.000 billion in sales.
--4. 2010 and 2012 are partial years in this dataset.
--5. 2011 is the only complete calendar year, so yearly
--  comparisons should consider the different date coverage.



--Task 8: Store Size vs Sales Performance
SELECT
    st.store,
    st.type,
    st.size,
    ROUND(SUM(s.weekly_sales), 2) AS total_sales
FROM stores_cleaned AS st
JOIN sales_cleaned AS s
    ON st.store = s.store
GROUP BY
    st.store,
    st.type,
    st.size
ORDER BY total_sales DESC;

--Business Insights:
--1. The top five sales-generating stores were all Type A stores.
--2. Their store sizes ranged approximately from 200,000 to 220,000.
--3. The lowest-performing stores generally had smaller store sizes.
--4. The results suggest a possible relationship between
-- store size and total sales.
--5. Store size alone cannot explain sales performance;
-- store type, location and other factors may also contribute.



--PHASE 5: BUSINESS DATA ANALYSIS - FINAL SUMMARY

--Key Business Findings:

--1. Overall recorded sales were approximately 6.74 billion.
--2. Store 20 generated the highest total sales.
--3. Store 33 generated the lowest total sales.
--4. Department 92 recorded the highest department sales.
--5. Store Type A generated the highest total sales.
--6. Holiday average sales were approximately 7.13% higher
--  than non-holiday average sales.
--7. July recorded the highest combined monthly sales.
--8. 2011 recorded the highest yearly sales.
--9. Larger stores generally showed higher total sales.

--Business Recommendations:

--1. Study successful practices of top-performing stores.
--2. Investigate low-performing stores.
--3. Focus on inventory planning for high-performing departments.
--4. Prepare inventory and staffing for holiday periods.
--5. Plan seasonal campaigns around strong sales months.
--6. Evaluate store size along with location and operating costs.

--Note:
--Recommendations are based on observed sales patterns.
--Further analysis is required before making major business decisions.



-- FEATURES DATA ANALYSIS
-- Task 1: Check Store-Date Uniqueness


SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT (store, date)) AS unique_store_date_pairs,
    COUNT(*) - COUNT(DISTINCT (store, date)) AS duplicate_store_date_rows
FROM features_cleaned;

/*

Findings:
1. features_cleaned contains 8,190 records.
2. All 8,190 Store-Date combinations are unique.
3. No duplicate Store-Date records were found.
4. The table is ready to join with sales_cleaned
   using store and date.
*/


--Task 2: Temperature vs Sales Analysis


SELECT
    CASE
        WHEN f.temperature < 30 THEN 'Below 30'
        WHEN f.temperature < 50 THEN '30-49.99'
        WHEN f.temperature < 70 THEN '50-69.99'
        WHEN f.temperature < 90 THEN '70-89.99'
        ELSE '90 and Above'
    END AS temperature_range,

    COUNT(*) AS total_records,

    ROUND(AVG(s.weekly_sales), 2) AS average_sales,

    ROUND(SUM(s.weekly_sales), 2) AS total_sales

FROM sales_cleaned AS s
JOIN features_cleaned AS f
    ON s.store = f.store
    AND s.date = f.date

GROUP BY temperature_range
ORDER BY MIN(f.temperature);
-- Divided temperature into five ranges to compare sales performance.
-- The 30-49.99 temperature range had the highest average sales of 16,523.73.
-- The 90 and Above range had the lowest average sales of 13,481.39.
-- The Below 30 range had average sales of 14,750.27.
-- Average sales varied across different temperature ranges.
-- Temperature alone does not prove the reason behind sales variations.
-- Seasonality, holidays, and store characteristics may also affect sales.




-- Task 3: Fuel Price vs Sales Analysis

SELECT
    CASE
        WHEN f.fuel_price < 2.50 THEN 'Below 2.50'
        WHEN f.fuel_price < 3.00 THEN '2.50-2.99'
        WHEN f.fuel_price < 3.50 THEN '3.00-3.49'
        ELSE '3.50 and Above'
    END AS fuel_price_range,

    COUNT(*) AS total_records,

    ROUND(AVG(s.weekly_sales), 2) AS average_sales,

    ROUND(SUM(s.weekly_sales), 2) AS total_sales

FROM sales_cleaned AS s
JOIN features_cleaned AS f
    ON s.store = f.store
    AND s.date = f.date

GROUP BY fuel_price_range
ORDER BY MIN(f.fuel_price);

-- Divided fuel prices into four ranges to compare sales performance.
-- The 3.00-3.49 range had the highest average sales of 16,412.81.
-- The Below 2.50 range had the lowest average sales of 12,375.82.
-- The Below 2.50 range contained only 38 records.
-- The 3.50 and Above range had the highest total sales of 3,158,947,291.13.
-- No consistent increasing or decreasing sales pattern was observed across fuel price ranges.
-- Fuel price alone does not prove a direct cause-and-effect relationship with sales.



-- Task 4: Markdown vs Sales Analysis

SELECT
    CASE
        WHEN f.markdown1 IS NULL THEN 'No Markdown Data'
        WHEN f.markdown1 = 0 THEN 'Zero Markdown'
        WHEN f.markdown1 > 0 THEN 'Positive Markdown'
        ELSE 'Negative Markdown'
    END AS markdown_status,
    COUNT(*) AS total_records,
    ROUND(AVG(s.weekly_sales), 2) AS average_sales,
    ROUND(SUM(s.weekly_sales), 2) AS total_sales
FROM sales_cleaned AS s
JOIN features_cleaned AS f
    ON s.store = f.store
    AND s.date = f.date
GROUP BY markdown_status
ORDER BY total_records DESC;

-- Compared sales performance based on markdown1 availability and values.
-- Records with positive markdown1 had average sales of 16,215.49.
-- Records with NULL markdown1 had average sales of 15,850.97.
-- Positive markdown records showed higher average sales than records with missing markdown1 data.
-- NULL markdown1 values represent missing data, not necessarily the absence of a promotion.
-- This analysis shows an association and does not prove that markdowns caused higher sales.



-- Task 5: CPI vs Sales Analysis

SELECT
    CASE
        WHEN f.cpi < 150 THEN 'Below 150'
        WHEN f.cpi < 175 THEN '150-174.99'
        WHEN f.cpi < 200 THEN '175-199.99'
        ELSE '200 and Above'
    END AS cpi_range,
    COUNT(*) AS total_records,
    ROUND(AVG(s.weekly_sales), 2) AS average_sales,
    ROUND(SUM(s.weekly_sales), 2) AS total_sales
FROM sales_cleaned AS s
JOIN features_cleaned AS f
    ON s.store = f.store
    AND s.date = f.date
WHERE f.cpi IS NOT NULL
GROUP BY cpi_range
ORDER BY MIN(f.cpi);

-- Divided CPI values into ranges to compare sales performance.
-- The Below 150 range had the highest average sales of 16,388.26.
-- The 175-199.99 range had the lowest average sales of 15,301.28.
-- No records were found in the 150-174.99 range.
-- Average sales did not show a consistent increasing or decreasing pattern across CPI ranges.
-- CPI alone does not explain changes in sales performance.



-- Task 6: Unemployment vs Sales Analysis

SELECT
    CASE
        WHEN f.unemployment < 5 THEN 'Below 5'
        WHEN f.unemployment < 7 THEN '5-6.99'
        WHEN f.unemployment < 9 THEN '7-8.99'
        ELSE '9 and Above'
    END AS unemployment_range,
    COUNT(*) AS total_records,
    ROUND(AVG(s.weekly_sales), 2) AS average_sales,
    ROUND(SUM(s.weekly_sales), 2) AS total_sales
FROM sales_cleaned AS s
JOIN features_cleaned AS f
    ON s.store = f.store
    AND s.date = f.date
WHERE f.unemployment IS NOT NULL
GROUP BY unemployment_range
ORDER BY MIN(f.unemployment);

-- Divided unemployment rates into four ranges to compare sales performance.
-- The Below 5 range had the highest average sales of 19,487.14.
-- The 9 and Above range had the lowest average sales of 13,717.12.
-- The 7-8.99 range had the highest total sales of 3,978,582,892.75.
-- The 7-8.99 range also contained the highest number of records.
-- Average sales did not show a consistent pattern across unemployment ranges.
-- Unemployment rate alone does not prove the reason behind sales variations.




-- Task 7: Combined Features Analysis and Business Insights
-- Analyzed the relationship between temperature, fuel price, markdowns, CPI, unemployment, and weekly sales.
-- The 30-49.99 temperature range had the highest average sales.
-- The 3.00-3.49 fuel price range had the highest average sales.
-- Records with positive markdown1 had higher average sales than records with missing markdown1 data.
-- The Below 150 CPI range had the highest average sales.
-- The Below 5 unemployment range had the highest average sales.
-- Sales performance varied across different external factors.
-- No single factor was proven to be the direct cause of sales changes.
-- Business decisions should consider multiple factors, including seasonality, holidays, promotions, and store characteristics.



-- Phase 6: Advanced SQL Analysis
-- Task 1: Rank Stores by Total Sales

WITH store_sales AS (
    SELECT
        store,
        ROUND(SUM(weekly_sales), 2) AS total_sales
    FROM sales_cleaned
    GROUP BY store
)
SELECT
    store,
    total_sales,
    RANK() OVER (ORDER BY total_sales DESC) AS sales_rank
FROM store_sales
ORDER BY sales_rank;

-- Used a CTE to calculate total sales for each store.
-- Applied the RANK() window function to rank stores by total sales.
-- Used DESC ordering to assign rank 1 to the highest-selling store.
-- Store 20 achieved the highest sales of 301,397,792.46.
-- Store 33 had the lowest sales of 37,160,221.96.
-- All 45 stores received a sales ranking.


-- Task 2: Department Ranking Within Each Store

WITH department_sales AS (
    SELECT
        store,
        dept,
        ROUND(SUM(weekly_sales), 2) AS total_sales
    FROM sales_cleaned
    GROUP BY store, dept
)
SELECT
    store,
    dept,
    total_sales,
    RANK() OVER (
        PARTITION BY store
        ORDER BY total_sales DESC
    ) AS department_rank
FROM department_sales
ORDER BY store, department_rank;

-- Calculated total sales for each department within every store.
-- Used the RANK() window function with PARTITION BY store.
-- Assigned department rankings separately within each store.
-- Each store received its own ranking starting from rank 1.
-- Department 92 ranked first in 19 stores.
-- Department 38 ranked first in 16 stores.
-- The analysis covered 45 stores and 3,331 store-department combinations.




-- Task 3: Comparison of RANK() and DENSE_RANK()
WITH department_sales AS (
    SELECT
        store,
        dept,
        ROUND(SUM(weekly_sales), 2) AS total_sales
    FROM sales_cleaned
    GROUP BY store, dept
)
SELECT
    store,
    dept,
    total_sales,

    RANK() OVER (
        PARTITION BY store
        ORDER BY total_sales DESC
    ) AS normal_rank,

    DENSE_RANK() OVER (
        PARTITION BY store
        ORDER BY total_sales DESC
    ) AS dense_rank

FROM department_sales
WHERE store = 1
ORDER BY store, normal_rank;

-- Applied RANK() and DENSE_RANK() to compare department rankings.
-- Used PARTITION BY store to calculate rankings separately for each store.
-- Both functions produced identical rankings for Store 1.
-- No departments in Store 1 had equal total sales.
-- RANK() skips the next rank after tied values.
-- DENSE_RANK() does not skip ranks after tied values.


-- Task 4: ROW_NUMBER() Window Function

WITH department_sales AS (
    SELECT
        store,
        dept,
        ROUND(SUM(weekly_sales), 2) AS total_sales
    FROM sales_cleaned
    GROUP BY store, dept
)
SELECT
    store,
    dept,
    total_sales,

    ROW_NUMBER() OVER (
        PARTITION BY store
        ORDER BY total_sales DESC
    ) AS row_number

FROM department_sales
WHERE store = 1
ORDER BY row_number;

-- Used ROW_NUMBER() to assign a unique sequential number to each department.
-- Applied PARTITION BY store to restart numbering for each store.
-- Ordered departments by total sales in descending order.
-- Store 1 contained 77 departments.
-- Department 92 received row number 1 with total sales of 19,370,632.64.
-- Department 47 received row number 77 with total sales of -2,562.00.



-- Task 5: Top 3 Departments in Every Store
WITH department_sales AS (
    SELECT
        store,
        dept,
        ROUND(SUM(weekly_sales), 2) AS total_sales
    FROM sales_cleaned
    GROUP BY store, dept
),

ranked_departments AS (
    SELECT
        store,
        dept,
        total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY store
            ORDER BY total_sales DESC
        ) AS row_num
    FROM department_sales
)

SELECT
    store,
    dept,
    total_sales,
    row_num
FROM ranked_departments
WHERE row_num <= 3
ORDER BY store, row_num;
-- Used ROW_NUMBER() to rank departments separately within each store.
-- Selected the top 3 departments using WHERE row_num <= 3.
-- Analyzed all 45 stores.
-- Retrieved 135 rows, representing 3 departments per store.
-- Department 92 ranked first in several stores.
-- Departments 38 and 72 also ranked first in multiple stores.
-- Store-level department performance varies across locations.


-- Task 6: Monthly Running Total of Sales
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', date)::DATE AS sales_month,
        SUM(weekly_sales) AS total_sales
    FROM sales_cleaned
    GROUP BY DATE_TRUNC('month', date)
)

SELECT
    sales_month,
    ROUND(total_sales, 2) AS monthly_sales,

    ROUND(
        SUM(total_sales) OVER (
            ORDER BY sales_month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ), 2
    ) AS running_total

FROM monthly_sales
ORDER BY sales_month;

-- Used DATE_TRUNC() to group sales by month.
-- Used a CTE to calculate monthly sales.
-- Applied SUM() as a window function to calculate cumulative sales.
-- Used ORDER BY sales_month to maintain chronological order.
-- Used ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW.
-- Calculated running totals from the first month to the current month.
-- The final running total was 6,737,218,987.11.
-- The final running total matched the overall sales calculated in Phase 5.



-- Task 7: Month-over-Month Sales Difference
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', date)::DATE AS sales_month,
        SUM(weekly_sales) AS total_sales
    FROM sales_cleaned
    GROUP BY DATE_TRUNC('month', date)
),

monthly_comparison AS (
    SELECT
        sales_month,
        total_sales,

        LAG(total_sales) OVER (
            ORDER BY sales_month
        ) AS previous_month_sales

    FROM monthly_sales
)

SELECT
    sales_month,
    ROUND(total_sales, 2) AS monthly_sales,
    ROUND(previous_month_sales, 2) AS previous_month_sales,

    ROUND(
        total_sales - previous_month_sales, 2
    ) AS sales_difference

FROM monthly_comparison
ORDER BY sales_month;

-- Aggregated weekly sales into monthly sales.
-- Used the LAG() window function to retrieve previous month's sales.
-- Calculated monthly sales differences by subtracting previous month sales.
-- Positive values represent an increase in sales.
-- Negative values represent a decrease in sales.
-- February 2010 had NULL previous month sales because it was the first available month.
-- December 2010 recorded the highest monthly increase of 85,907,162.58.
-- January 2011 recorded the largest monthly decrease of 125,056,565.89.



-- Task 8: Month-over-Month Sales Growth Percentage

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', date)::DATE AS sales_month,
        SUM(weekly_sales) AS total_sales
    FROM sales_cleaned
    GROUP BY DATE_TRUNC('month', date)
),

monthly_comparison AS (
    SELECT
        sales_month,
        total_sales,
        LAG(total_sales) OVER (
            ORDER BY sales_month
        ) AS previous_month_sales
    FROM monthly_sales
)

SELECT
    sales_month,
    ROUND(total_sales, 2) AS monthly_sales,
    ROUND(previous_month_sales, 2) AS previous_month_sales,

    ROUND(
        ((total_sales - previous_month_sales)
        / NULLIF(previous_month_sales, 0)) * 100,
        2
    ) AS growth_percentage

FROM monthly_comparison
ORDER BY sales_month;

-- Used monthly sales and the LAG() window function to compare consecutive months.
-- Calculated sales growth percentage using the previous month's sales as the baseline.
-- Used NULLIF() to prevent division-by-zero errors.
-- Positive percentages indicate sales growth.
-- Negative percentages indicate a decline in sales.
-- December 2010 recorded the highest monthly growth of 42.35%.
-- January 2011 recorded the largest monthly decline of 43.31%.



-- Task 9: Year-over-Year Sales Difference and Growth Percentage
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', date)::DATE AS sales_month,
        SUM(weekly_sales) AS total_sales
    FROM sales_cleaned
    GROUP BY DATE_TRUNC('month', date)
),

yearly_comparison AS (
    SELECT
        sales_month,
        total_sales,

        LAG(total_sales, 12) OVER (
            ORDER BY sales_month
        ) AS previous_year_sales

    FROM monthly_sales
)

SELECT
    sales_month,
    ROUND(total_sales, 2) AS monthly_sales,
    ROUND(previous_year_sales, 2) AS previous_year_sales,

    ROUND(
        total_sales - previous_year_sales, 2
    ) AS yoy_difference,

    ROUND(
        ((total_sales - previous_year_sales)
        / NULLIF(previous_year_sales, 0)) * 100,
        2
    ) AS yoy_growth_percentage

FROM yearly_comparison
ORDER BY sales_month;
-- Aggregated weekly sales into monthly sales.
-- Used LAG() with an offset of 12 to retrieve the same month's sales from the previous year.
-- Calculated YoY sales difference by subtracting previous year sales from current year sales.
-- Calculated YoY growth percentage using previous year sales as the baseline.
-- Used NULLIF() to prevent division-by-zero errors.
-- February 2010 to January 2011 had NULL previous year values because matching prior-year months were unavailable.
-- March 2012 recorded the highest YoY growth of 29.08%.
-- July 2012 recorded the largest YoY decline of 18.44%.
-- YoY analysis helps identify annual sales growth, declines, and seasonal patterns.



-- Task 10: Top 5 Stores Sales Contribution Analysis
WITH store_sales AS (
    SELECT
        store,
        SUM(weekly_sales) AS total_sales
    FROM sales_cleaned
    GROUP BY store
),

ranked_stores AS (
    SELECT
        store,
        total_sales,
        RANK() OVER (ORDER BY total_sales DESC) AS sales_rank,
        SUM(total_sales) OVER () AS all_stores_sales
    FROM store_sales
)

SELECT
    store,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(
        total_sales * 100.0 / all_stores_sales,
        2
    ) AS sales_contribution_percentage
FROM ranked_stores
WHERE sales_rank <= 5
ORDER BY sales_rank;

-- Calculated total sales for all 45 stores.
-- Ranked stores using the RANK() window function.
-- Identified the top 5 stores based on total sales.
-- Calculated the combined sales of the top 5 stores.
-- Top 5 stores generated total sales of 1,451,841,801.96.
-- Overall sales across all stores were 6,737,218,987.11.
-- Top 5 stores contributed 21.55% of overall sales.
-- The analysis highlights the contribution of the highest-performing stores.
-- Individual contribution percentages were calculated using total sales across all 45 stores as the denominator.




-- PHASE 6: ADVANCED SQL ANALYSIS - FINAL SUMMARY

-- Completed 10 advanced SQL analysis tasks.
-- Used Common Table Expressions (CTEs) to organize complex queries.
-- Applied RANK(), DENSE_RANK(), and ROW_NUMBER() window functions.
-- Used PARTITION BY to rank departments separately within each store.
-- Identified the top 3 departments in every store.
-- Calculated monthly running totals using SUM() OVER().
-- Used LAG() to compare current and previous month sales.
-- Calculated Month-over-Month sales differences and growth percentages.
-- Calculated Year-over-Year sales differences and growth percentages.
-- Analyzed individual store sales contribution.
-- Identified the top 5 stores based on total sales.
-- Top 5 stores generated combined sales of 1,451,841,801.96.
-- Total sales across all 45 stores were 6,737,218,987.11.
-- Top 5 stores contributed 21.55% of overall sales.
-- Applied advanced SQL techniques to identify sales trends and business performance.

-- PHASE 6 STATUS: COMPLETED




-- Phase 7: Business Insights and Final Report
-- Task 1: Overall Business Performance Summary

-- The business generated total sales of 6.74 billion across 45 stores.
-- The top 5 stores contributed 21.55% of overall sales.
-- The remaining 40 stores contributed 78.45% of overall sales.
-- Holiday records had higher average weekly sales than non-holiday records.
-- Non-holiday records generated higher total sales due to a much larger number of records.
-- Both top-performing and remaining stores play an important role in overall business performance.


-- Task 2: Store Performance Insights

-- Store 20 was the highest-performing store with total sales of 301,397,792.46.
-- Store 33 was the lowest-performing store with total sales of 37,160,221.96.
-- A significant sales performance difference was observed between the top and lowest-performing stores.
-- Management should analyze the successful practices of high-performing stores.
-- Potentially effective strategies should be evaluated for implementation in low-performing stores.
-- Store-level differences such as location, size, customer demand, and operating conditions should also be investigated.


-- Task 3: Department Performance Insights

-- Department 92 generated the highest total sales of 483,943,341.87.
-- Department 95 ranked second with total sales of 449,320,162.52.
-- Department 38 ranked third with total sales of 393,118,136.92.
-- Department 92 can be used as a benchmark for analyzing department performance.
-- Management should investigate the factors behind Department 92's strong sales performance.
-- Successful practices should be evaluated for improving other departments.


-- Task 4: Holiday and Seasonal Sales Insights

-- Holiday records had higher average weekly sales than non-holiday records.
-- Non-holiday records generated higher total sales due to a larger number of records.
-- July recorded the highest combined monthly sales of 650,000,977.25.
-- January recorded the lowest combined monthly sales of 332,598,438.49.
-- Management should analyze product demand and inventory patterns during high-performing months.
-- Successful inventory and sales strategies should be evaluated for lower-performing months.
-- Seasonal demand and customer preferences should be considered when planning inventory.


-- Task 5: External Factors and Sales Insights

-- Analyzed temperature, fuel prices, markdowns, CPI, and unemployment rates.
-- Sales performance varied across different external factor ranges.
-- No single external factor was proven to be the direct cause of sales changes.
-- Management should consider multiple external factors when making business decisions.
-- Inventory, pricing, and promotional strategies should account for changing market conditions.
-- Business decisions should be based on combined analysis rather than a single factor.




-- Recommendation 1: Improve Store and Department Performance
-- Identify the highest-performing stores and departments.
-- Analyze the factors contributing to their strong sales performance.
-- Identify successful practices related to inventory, product demand, and sales strategies.
-- Evaluate the possibility of applying these practices to lower-performing stores and departments.
-- Monitor performance after implementing improvement strategies.

-- Recommendation 2: Holiday Promotions and Discounts
-- Introduce special discount packages and promotional offers during holiday periods.
-- Focus promotions on products with high holiday demand.
-- Use historical holiday sales data to plan promotional campaigns.
-- Monitor sales growth and profit margins to evaluate promotion effectiveness.

-- Recommendation 3: Seasonal Sales Improvement
-- Identify products with high customer demand during January.
-- Introduce targeted discounts and promotional offers for relevant products.
-- Analyze the successful sales strategies and product demand patterns observed in July.
-- Evaluate suitable July strategies for implementation during January.
-- Monitor sales performance to measure the effectiveness of seasonal campaigns.

-- Recommendation 4: External Factors-Based Business Strategy
-- Monitor temperature changes and identify weather-related product demand.
-- Offer targeted promotions on products relevant to current weather conditions.
-- Consider fuel prices when planning transportation and supply costs.
-- Evaluate markdown effectiveness while monitoring profit margins.
-- Consider CPI and unemployment trends when planning pricing and promotional strategies.
-- Use multiple external factors to support inventory and marketing decisions.


