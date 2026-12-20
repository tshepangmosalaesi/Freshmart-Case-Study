-- Databricks notebook source
---Trasnasctions Data
SELECT *
FROM case.study.transactions
LIMIT 100;


SELECT Count(DISTINCT transaction_id)
        --COUNT(*)
FROM case.study.transactions;
GROUP BY transaction_id
;








SELECT transaction_id,
        COUNT(*)
FROM case.study.transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1;
--Therefore all the Transaction ID's are unique.
SELECT COUNT(*),
        COUNT(DISTINCT transaction_date)
FROM case.study.transactions;
--We have 365 transaction dates, meaning rhe store ran all day of the week 365 days without closing.



-----------------------------------------------------------------------------------------
SELECT  transaction_id,
        transaction_date,
        basket_value_zar,
        ROUND(SUM(basket_value_zar)  OVER (PARTITION BY YEAR(transaction_date) 
        ORDER BY transaction_date),2)  AS YTD,
        ROUND(SUM(basket_value_zar)  OVER (PARTITION BY YEAR(transaction_date), MONTH(transaction_date) 
        ORDER BY transaction_date),2)  AS MTD,
        ROUND(SUM(basket_value_zar)  OVER (PARTITION BY YEAR(transaction_date), QUARTER(transaction_date) 
        ORDER BY transaction_date),2)  AS QTD
FROM case.study.transactions;



WITH daily_totals AS (
    SELECT 
        transaction_date,
        SUM(basket_value_zar) AS daily_sales
    FROM case.study.transactions
    GROUP BY transaction_date
)
SELECT 
    transaction_date,
    ROUND(daily_sales, 2) AS daily_sales,
    ROUND(SUM(daily_sales) OVER (
        PARTITION BY YEAR(transaction_date) 
        ORDER BY transaction_date
    ), 2) AS YTD,
    ROUND(SUM(daily_sales) OVER (
        PARTITION BY YEAR(transaction_date), MONTH(transaction_date) 
        ORDER BY transaction_date
    ), 2) AS MTD,
    ROUND(SUM(daily_sales) OVER (
        PARTITION BY YEAR(transaction_date), QUARTER(transaction_date) 
        ORDER BY transaction_date
    ), 2) AS QTD
FROM daily_totals
ORDER BY transaction_date;


-----------------------------------------------------------------------------------------

SELECT  COUNT(*),
payment_method
FROM case.study.transactions
GROUP BY payment_method;

----checking the average numbere of items and basket value, to plot visualization from Jan-Feb
SELECT MONTH(transaction_date) AS month_num,
        MONTHNAME(transaction_date)         AS transaction_month,
      AVG(num_items)                  AS avg_num_items,
        AVG(basket_value_zar)           AS avg_basket_value_zar
FROM case.study.transactions
GROUP BY MONTH(transaction_date) ,MONTHNAME(transaction_date)
ORDER BY MONTH(transaction_date) ASC;

--CHECKING THE RELATIONSHIP, BETWEEN THE NUMBER OF ITEMS BOUGHT ANR REVENUE
SELECT  COUNT(transaction_id)              AS transaction_colume,
        MONTH(transaction_date) AS month_num,
        MONTHNAME(transaction_date)         AS transaction_month,
        SUM(num_items)                  AS total_num_items,
        SUM(basket_value_zar)           AS total_basket_value_zar,
      AVG(num_items)                  AS avg_num_items,
        AVG(basket_value_zar)           AS avg_basket_value_zar
FROM case.study.transactions
GROUP BY MONTH(transaction_date) ,MONTHNAME(transaction_date)
ORDER BY MONTH(transaction_date) ASC;
--the number of iems and the Revenue have a linear relationship




---Checking the actual average values specifically for Jan and Dec
SELECT 
        MONTHNAME(transaction_date)         AS transaction_month,
      Round(AVG(num_items),2)                  AS avg_num_items,
        ROUND(AVG(basket_value_zar),2)           AS avg_basket_value_zar
FROM case.study.transactions
GROUP BY MONTHNAME(transaction_date)
HAVING MONTHNAME(transaction_date) IN('Jan','Dec');
--Jan: avg_num_items = 14.75 avg_basket_value_zar = 299.82
--Dec: avg_num_items = 12.06 avg_basket_value_zar = 248.56
--Perceentage avg_num_items Decrease = (12.06-14.75)/14.75*100 = -18.24 %
--Perceentage avg_basket_value_zar Decrease = (248.56-299.82)/299.82*100 = -17.10 %

-----------------

-----------------




SELECT COUNT(customer_id),
        MONTHNAME(transaction_date)
FROM case.study.transactions
GROUP BY MONTHNAME(transaction_date)
HAVING MONTHNAME(transaction_date) IN('Jan','Dec');


SELECT 
    -- Extracting year and month to track the trend over time
   -- EXTRACT(YEAR FROM transaction_date) AS transaction_year,
    EXTRACT(MONTH FROM transaction_date) AS transaction_month,
    
    -- Total volume tracking
    COUNT(transaction_id) AS total_visits,
    SUM(num_items) AS total_items_sold,
    SUM(basket_value_zar) AS total_revenue_zar,
    
    -- Core validation metrics (averages per visit)
    AVG(num_items) AS units_per_transaction_upt,
    AVG(basket_value_zar) AS average_transaction_value_atv
FROM 
        case.study.transactions

GROUP BY 
    --EXTRACT(YEAR FROM transaction_date),
    EXTRACT(MONTH FROM transaction_date)
ORDER BY 
    --transaction_year ASC, 
    transaction_month ASC;
--------------------------------------------

SELECT 
    -- Time Dimensions
    --EXTRACT(YEAR FROM t.transaction_date) AS transaction_year,
    EXTRACT(MONTH FROM t.transaction_date) AS transaction_month,
    
    -- Store Segmentation Fields
    s.store_format,
    s.has_nearby_competitor,
    
    -- Performance Metrics
    COUNT(t.transaction_id) AS total_visits,
    AVG(t.num_items) AS units_per_transaction_upt,
    AVG(t.basket_value_zar) AS average_transaction_value_atv
FROM 
    case.study.transactions t
LEFT JOIN 
    case.study.stores s ON t.store_id = s.store_id
GROUP BY 
    --EXTRACT(YEAR FROM t.transaction_date),
    EXTRACT(MONTH FROM t.transaction_date),
    s.store_format,
    s.has_nearby_competitor
ORDER BY 
    --transaction_year ASC, 
    transaction_month ASC,
    s.store_format ASC,
    s.has_nearby_competitor DESC;




---------------------------------TRANSACTIONS ANALYSIS--------------------------------------------------
--To check the overall summary of the Transacrtions table, first 100 rows
SELECT *
FROM case.study.transactions
LIMIT 10;

--To check the minimum and maximum transaction dates within the dataset
SELECT MIN(transaction_date) AS min_date,
        MAX(transaction_date) AS max_date
FROM case.study.transactions;
--Therefore minimum is 2025-01-01 and Maximum is 2025-12-31


SELECT *,
        MONTHNAME(transaction_date)      AS transaction_month
FROM case.study.transactions;


SELECT COUNT( is_loyalty_member)
FROM case.study.transactions;

---Count the number of layal and unloyal customers
SELECT COUNT(*)         AS count_loyalty,
       is_loyalty_member
FROM case.study.transactions
GROUP BY is_loyalty_member;
--Therefore loyal = 28656 members and unloyal = 35674 members 



--To check the unique day of weeks within our dataset
SELECT DISTINCT day_of_week
FROM case.study.transactions;

--Check the minimum and maximum number of items bought for the whole year
SELECT MIN(num_items) AS min_no_of_items,
        MAX(num_items) AS max_no_of_items
FROM case.study.transactions;

--Check the minimum and maximum amout spent for the whole year
SELECT MIN(basket_value_zar) AS min_basket_value_zar,
        MAX(basket_value_zar) AS max_basket_value_zar
FROM case.study.transactions;










--------------------------------------------------------------------------------------------------------

--Check all 42 stores in the retail, withought limiting it as 42 is a small number
SELECT *
FROM case.study.stores
;

SELECT *
FROM case.study.stockouts;

SELECT COUNT(DISTINCT category)  
FROM case.study.stockouts;
---Thus there is only one product category which run s out which is the Household products

SELECT COUNT(category) , 
        count(stockout_id),
        count(DISTINCT store_id)
FROM case.study.stockouts;




