-- Databricks notebook source
WITH freshmart_transactions AS(
SELECT  transaction_id,
        store_id,
        transaction_date,
        MONTH(transaction_date)              AS transaction_month,
        QUARTER(transaction_date)            AS transaction_quarter,
        CASE 
            WHEN MONTH(transaction_date) BETWEEN 1 AND 6 THEN 'Semester 1'
            WHEN MONTH(transaction_date) BETWEEN 7 AND 12 THEN 'Semester 2'
            ELSE 'Unknown'
    END AS transaction_semester,
        day_of_week,
        COALESCE(customer_id ,'Disloyal')     AS customer_id,
        is_loyalty_member,
        num_items,
        basket_value_zar,
        payment_method
FROM case.study.transactions
),

freshmart_stores AS(
SELECT  store_id,
        store_name,
        province,
        store_format,
        floor_area_sqm,
        opened_year,
        region_manager,
        has_nearby_competitor,
        COALESCE(competitor_open_date,'No Competitor')      AS competitor_open_date
FROM case.study.stores
),

freshmart_stockouts AS (
SELECT  stockout_id,
        store_id,
        date,
        category,
        note
FROM case.study.stockouts
)

SELECT  COALESCE(A.store_id, B.store_id, C.store_id)    AS shop_id,
        transaction_id,
        transaction_date,
        transaction_month,
        transaction_quarter,
        transaction_semester, 
        day_of_week,
        customer_id,
        is_loyalty_member,
        num_items,
        basket_value_zar,
        payment_method,

        store_name,
        province,
        store_format,
        floor_area_sqm,
        opened_year,
        region_manager,
        has_nearby_competitor,
        competitor_open_date,
        CASE 
            WHEN has_nearby_competitor ='Yes' AND transaction_date < competitor_open_date THEN 'Before Competition'
            WHEN has_nearby_competitor = 'Yes' AND transaction_date >= competitor_open_date THEN 'After Competition'
            ELSE 'No Competition'
        END AS competition_timeline_period,
 




        stockout_id,
        date,
        category,
        note


FROM freshmart_transactions AS A
LEFT JOIN freshmart_stores AS B
ON A.store_id = B.store_id
LEFT JOIN freshmart_stockouts AS C
ON A.store_id = C.store_id
GROUP BY ALL;
 
