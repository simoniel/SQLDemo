USE TestDB;

SELECT * FROM sales;

-- 1. Find the total sales
SELECT SUM(num_sales) AS total_sales 
FROM sales;

-- 2. Find the avg daily sale
SELECT AVG(CAST(num_sales AS FLOAT)) AS avg_sales
FROM sales;

-- 3. Find the day with the highest sale
SELECT TOP 1 dt
FROM sales
ORDER BY num_sales DESC;

-- 4. Count number of sale days
SELECT COUNT(*) AS n_sale_days
FROM sales;

-- 5. Running total: comulative sales over time
SELECT  dt, 
        num_sales, 
        SUM(num_sales) OVER(ORDER BY dt) AS running_tot
FROM sales;

-- 6. Rank days by sales
SELECT  dt, 
        num_sales,
        RANK() OVER (ORDER BY num_sales DESC) as ranking
FROM sales
ORDER BY dt;

-- 7. Find the days with n sales above avg
SELECT dt, num_sales
FROM sales
WHERE num_sales > 
      (SELECT AVG(CAST(num_sales AS FLOAT)) FROM sales);

-- 8. Find missing dates
WITH dates AS ( SELECT DATEADD(DAY, n, CAST('2025-01-01' AS DATE)) AS dt
                FROM ( SELECT TOP 7 
                            ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) -1 AS n
                        FROM sys.all_objects
                     ) t
            )
SELECT d.dt
FROM dates d
LEFT JOIN sales s
ON d.dt = s.dt
WHERE s.dt IS NULL
;

-- 9. Fill missing sales using previous value
WITH dates AS ( SELECT DATEADD(DAY, n-1, CAST('2025-01-01' AS DATE)) AS dt
                FROM ( SELECT TOP 7 ROW_NUMBER() OVER( ORDER BY (SELECT NULL) ) AS n
                        FROM sys.all_objects
                ) t
            )
SELECT  dates.dt,
        COALESCE(sales.num_sales, 
                LAG(sales.num_sales) OVER (ORDER BY dates.dt) 
        ) AS corr_num_sales,
        COALESCE(sales.num_sales, 
                 AVG(CAST(sales.num_sales AS FLOAT)) OVER (ORDER BY (SELECT NULL)) 
        ) AS corr_num_sales_2,
        CAST(COALESCE(sales.num_sales, 
                (LAG(sales.num_sales) OVER (ORDER BY dates.dt) 
                +LEAD(sales.num_sales) OVER (ORDER BY dates.dt))/2. 
        ) AS DECIMAL (10,2)) AS corr_num_sales_3
FROM dates
LEFT JOIN sales
ON dates.dt=sales.dt
ORDER BY dates.dt
;

-- 10. Compute 3-days moving avg
SELECT  dt,
        num_sales,
        AVG(num_sales) 
            OVER(ORDER BY dt
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) 
        AS rolling_avg
FROM sales;

-- 11. Compute n days with increase of sales
WITH flags AS (SELECT   dt,
                        num_sales,
                        CASE
                            WHEN num_sales>LAG(num_sales) OVER(ORDER BY dt) THEN 1
                            ELSE 0
                        END AS incr_flag
                FROM sales
    ),
    groups AS ( SELECT  dt,
                        num_sales,
                        incr_flag,
                        ROW_NUMBER() OVER(ORDER BY dt) AS grp1,
                        ROW_NUMBER() OVER(PARTITION BY incr_flag ORDER BY dt) AS grp2
                FROM flags
    ),
    counting AS ( SELECT  COUNT(*) AS tot
                FROM groups
                GROUP BY grp1-grp2 
    )

SELECT  MAX(tot) AS longest_strike_increase
FROM counting;

-- 13. Find gaps between sales days

WITH flags AS ( SELECT  dt,
                        num_sales,
                        DATEDIFF(DAY,
                                COALESCE(LAG(dt) OVER(ORDER BY dt),dt),
                                dt
                        ) AS day_diff
                FROM sales
    )
    
SELECT  dt,
        day_diff
FROM flags
-- WHERE day_diff>1
;
    
                
-- 14. Find the longest streak of sales days

WITH flags AS ( SELECT  dt,
                        num_sales,
                        DATEDIFF(DAY,
                                COALESCE(LAG(dt) OVER(ORDER BY dt),dt),
                                dt
                        ) AS day_diff
                FROM sales
    ), 
    groups AS (SELECT  dt,
                        day_diff, 
                        CASE 
                            WHEN day_diff> 1 THEN dt
                            ELSE DATEADD(DAY, -day_diff, dt) 
                        END AS grp
                FROM flags
    )
    
SELECT TOP 1 COUNT(*) AS tot
FROM groups
GROUP BY grp
ORDER BY tot DESC
;
    