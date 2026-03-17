USE TestDB;

-- 1. Return the rank of each product price in each category 
-- and show the top 2 most expensive products per category
WITH ranking AS (SELECT product_id,
                        category,
                        price,
                        RANK() OVER (PARTITION BY category ORDER BY price DESC) AS price_rank_by_cat
                FROM products
    )

SELECT * 
FROM ranking 
WHERE price_rank_by_cat < 3

-- 2. Running total spent by each customer over time

SELECT  *,
        SUM(amount) OVER(PARTITION BY customer_id 
                        ORDER BY order_date) AS running_tot
FROM orders;

-- 3. Find the first order per each customer
WITH ranking AS (SELECT  *, 
                        RANK() OVER (PARTITION BY customer_id ORDER BY order_date) AS date_rank
                FROM orders
    )
SELECT * 
FROM ranking
WHERE date_rank = 1;

-- 4. Days since previous order
WITH dates AS (SELECT  *,
                        COALESCE(
                            LAG(order_date) OVER(PARTITION BY customer_id ORDER BY order_date), order_date 
                        ) AS prev_order_date
                FROM orders
    )

SELECT  customer_id,
        order_date,
        prev_order_date,
        DATEDIFF(DAY, prev_order_date, order_date) AS day_diff
FROM dates;

-- 5. Find customers whose spending increased compared to their previous order
WITH spending AS (  SELECT * ,
                            COALESCE(
                                LAG(amount) OVER(PARTITION BY customer_id ORDER BY order_date), amount
                            ) AS prev_spending
                    FROM orders
    ),
    flags AS (  SELECT  customer_id,
                        amount,
                        prev_spending,
                        CASE 
                            WHEN amount-prev_spending>0 THEN 1
                            ELSE 0
                        END AS incr_flag
                FROM spending
    )
SELECT DISTINCT * 
FROM flags
WHERE flags.incr_flag=1;

-- 6. Longest purchase streak
WITH flags AS ( SELECT  *,
                        DATEADD(DAY, 
                                -ROW_NUMBER() OVER(PARTITION BY customer_id ORDER BY dt) ,
                                dt
                        ) AS idx
                FROM purchases 
                WHERE purchased=1
    )
SELECT TOP 1 customer_id, 
        COUNT(*) AS streak
FROM flags
GROUP BY idx,
        customer_id
ORDER BY streak DESC;

-- 7. Percentage of total sales per store

SELECT  store,
        --SUM(sales) AS tot_sales_per_store,
        100*SUM(sales)/
        (SELECT SUM(sales) FROM stores) AS perc_tot_sales_per_store
FROM stores
GROUP BY store;

-- 8. Detect missing dates

WITH ref_dates AS ( SELECT DATEADD(DAY, n-1, CAST('2025-01-01' AS DATE)) AS ref_dt
                    FROM (
                        SELECT TOP 9 ROW_NUMBER() 
                                    OVER(ORDER BY (SELECT(NULL)) ) AS n
                        FROM sys.all_objects
                    ) t
    )

SELECT  ref_dates.ref_dt AS missing_dates
FROM ref_dates 
LEFT JOIN dates
ON ref_dates.ref_dt = dates.dt
WHERE dates.dt IS NULL
;

-- 9. Top 3 products per category by sales

WITH price_rank AS (SELECT  product_id,
                            category,
                            price,
                            RANK() OVER(PARTITION BY category ORDER BY price DESC) 
                            AS price_rank_by_cat
                    FROM products
    )

SELECT  *
FROM price_rank
WHERE price_rank_by_cat < 4
ORDER BY  category,  price_rank_by_cat
;

-- 9. Median sales per store
-- my solution: compute by end...

WITH means AS ( SELECT  *,
                        ROW_NUMBER() OVER (PARTITION BY category ORDER BY price) 
                        AS row_num_by_cat,
                        CAST(
                            AVG(price) OVER (PARTITION BY category 
                                            ORDER BY price
                                            ROWS BETWEEN CURRENT ROW AND 1 FOLLOWING)
                            AS DECIMAL(10,2)
                        ) AS rolling_mean
                FROM products
    ),
    flags AS (  SELECT  category,
                        CEILING( COUNT(*) /2. ) AS idx
                FROM products
                GROUP BY category
    )

SELECT  means.category,
        CASE
            WHEN (idx%2=0) THEN means.rolling_mean
            ELSE means.price
        END AS median
FROM means 
INNER JOIN flags
ON flags.category = means.category AND flags.idx = means.row_num_by_cat ;

-- using percentile (better)

WITH means AS (SELECT  *,
                        ROW_NUMBER() 
                            OVER (PARTITION BY category ORDER BY price) 
                        AS row_num,
                        PERCENTILE_CONT(0.5) 
                            WITHIN GROUP (ORDER BY price) 
                            OVER (PARTITION BY category)
                        AS median
                FROM products
    )

SELECT  category, 
        median
FROM means
WHERE row_num = 1;


-- 10. Checking and handling duplicates

-- counting duplicates
SELECT  email,
        COUNT(*) AS cnt      
FROM customers
GROUP BY email
HAVING COUNT(*) > 1;

-- inspecting duplicates
SELECT *
FROM customers
WHERE email IN (
    SELECT email
    FROM customers
    GROUP BY email
    HAVING COUNT(*) > 1
)
ORDER BY email;

-- filtering out duplicates
WITH helper AS (SELECT  id,
                        email,
                        ROW_NUMBER() OVER(PARTITION BY email ORDER BY id) AS row_num
                FROM customers
    )

SELECT  * 
FROM helper
WHERE helper.row_num=1;

-- setting duplicates to unknown
WITH helper AS (SELECT  id,
                        email,
                        ROW_NUMBER() OVER(PARTITION BY email ORDER BY id) AS row_num
                FROM customers
    )

SELECT  *, 
        CASE 
            WHEN (helper.row_num>1) THEN 'unknown'
            ELSE email 
        END AS email_clean
FROM helper


-- bonus 
/*
SELECT  *,
        CASE
            WHEN LOWER(state) IN ('texas', 'tx', 'tx.', 'tex') THEN 'TX'
            WHEN LOWER(state) IN (...........) THEN '....'
            ELSE 'Unknown'
        END
FROM xxxx
*/