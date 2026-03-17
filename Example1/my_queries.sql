USE TestDB;

-- limit number of row
--SELECT TOP 3 * FROM sales;

-- look at the table
SELECT * FROM sales;

-- generate a series of dates

SELECT '2025-01-01' AS dt
UNION 
SELECT '2025-01-02'
UNION
SELECT '2025-01-02'


-- combine series of dates with initial table

SELECT sq.dt, sales.num_sales FROM
(SELECT '2025-01-01' AS dt
UNION 
SELECT '2025-01-02'
UNION
SELECT '2025-01-03'
UNION
SELECT '2025-01-04'
UNION
SELECT '2025-01-05'
UNION
SELECT '2025-01-06'
UNION
SELECT '2025-01-07'
) AS sq
LEFT JOIN sales 
ON sq.dt=sales.dt
;


-- rewite subquery as a cte
WITH cte AS (SELECT '2025-01-01' AS dt
            UNION 
            SELECT '2025-01-02'
            UNION
            SELECT '2025-01-03'
            UNION
            SELECT '2025-01-04'
            UNION
            SELECT '2025-01-05'
            UNION
            SELECT '2025-01-06'
            UNION
            SELECT '2025-01-07')

SELECT cte.dt, sales.num_sales FROM cte
LEFT JOIN sales
ON cte.dt = sales.dt;

-- rewite cte as recursive cte

WITH  cte AS (  SELECT CAST('2025-01-01' AS DATE) AS dt
                UNION ALL
                SELECT DATEADD(DAY, 1, dt)
                FROM cte
                WHERE dt < CAST('2025-01-07' AS DATE)
            )
SELECT cte.dt, sales.num_sales FROM cte 
LEFT JOIN sales
ON cte.dt = sales.dt 
OPTION (MAXRECURSION 100);

-- Fill null values

WITH  cte AS (  SELECT CAST('2025-01-01' AS DATE) AS dt
                UNION ALL
                SELECT DATEADD(DAY, 1, dt)
                FROM cte
                WHERE dt < CAST('2025-01-07' AS DATE)
            )
SELECT cte.dt, sales.num_sales, 
       COALESCE(sales.num_sales, 0) AS sales_estimate, 
       COALESCE(sales.num_sales, 
                (SELECT AVG(CAST(sales.num_sales AS FLOAT)) FROM sales) 
                ) AS sales_estimate_2
FROM cte LEFT JOIN sales ON cte.dt = sales.dt 
OPTION (MAXRECURSION 100);

-- Introduce window functions
SELECT  dt, num_sales,
        ROW_NUMBER() OVER(ORDER BY dt) AS row_numb,
        LAG(num_sales) OVER(ORDER BY num_sales) AS pior_row,
        LEAD(num_sales) OVER(ORDER BY num_sales) AS next_row
FROM sales;

-- putting all togheter

WITH  cte AS (  SELECT CAST('2025-01-01' AS DATE) AS dt
                UNION ALL
                SELECT DATEADD(DAY, 1, dt)
                FROM cte
                WHERE dt < CAST('2025-01-07' AS DATE)
            )
SELECT cte.dt, 
        COALESCE(sales.num_sales, 
                (
                CAST((LAG(sales.num_sales) OVER( ORDER BY(cte.dt) ) 
                + LEAD(sales.num_sales) OVER( ORDER BY(cte.dt) ) )/2. AS DECIMAL (10,1))
                ) 
                ) AS sales_estimate_3
FROM cte LEFT JOIN sales ON cte.dt = sales.dt 
OPTION (MAXRECURSION 100);



--- TEST, level BASIC
CREATE TABLE summary(
    label VARCHAR(20),
    result FLOAT
);

INSERT INTO summary (label, result)
VALUES 
    ('total', (SELECT SUM(num_sales) FROM sales) ), 
    ('average', (SELECT AVG(CAST (num_sales AS FLOAT)) FROM sales) ),
    ('max n sales', (SELECT MAX(num_sales) FROM sales) ),
    ('tot days', (SELECT COUNT(*) FROM sales) )
    ; 

SELECT * FROM summary;

DROP TABLE summary;

SELECT TOP 1 dt FROM sales
ORDER BY num_sales DESC;

SELECT  dt, num_sales, 
        SUM(num_sales) OVER (ORDER BY dt) AS rolling_tot
FROM sales;

SELECT  dt, num_sales,
        RANK() OVER(ORDER BY num_sales DESC) AS RANK
FROM sales;
--ORDER BY dt;

WITH cte AS (SELECT AVG(CAST(num_sales AS FLOAT)) AS mean FROM sales
            )

SELECT  sales.dt FROM sales
WHERE sales.num_sales > (SELECT cte.mean FROM cte);


---------------------
-- Find missing dates
WITH cte AS (SELECT CAST('2025-01-01' AS DATE) AS dt 
            UNION ALL
            SELECT DATEADD(DAY, 1, dt) FROM cte
            WHERE dt < CAST('2025-01-07' AS DATE)
)
SELECT cte.dt FROM cte
LEFT JOIN sales s
ON cte.dt=s.dt
WHERE s.dt IS NULL
OPTION (MAXRECURSION 1000);
;


-- Replace values of missing dates with value above
WITH cte AS (SELECT CAST('2025-01-01' AS DATE) AS dt 
            UNION ALL
            SELECT DATEADD(DAY, 1, dt) FROM cte
            WHERE dt < CAST('2025-01-07' AS DATE)
)
SELECT  cte.dt,
        COALESCE(s.num_sales, 
                LAG(s.num_sales) OVER( ORDER BY (cte.dt)) ) AS expt_num_sales
FROM cte
LEFT JOIN sales s
ON cte.dt=s.dt
OPTION (MAXRECURSION 1000);
;


-- Moving avg or rolling avg
SELECT dt,
       num_sales,
       AVG(CAST(num_sales AS FLOAT)) OVER () AS avg_all,
       CAST(AVG(CAST(num_sales AS FLOAT)) OVER (
           ORDER BY dt
           ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ) AS DECIMAL(10,2)) AS avg_3days
FROM sales;

-- Find consecutive days with increase sales
SELECT  dt, 
        num_sales, 
        CASE
            WHEN num_sales > COALESCE( LAG(num_sales) OVER(ORDER BY dt) , 0) 
            THEN 1
            ELSE 0
        END AS incr_days
FROM sales
;

with cte AS (
    SELECT  dt, 
        num_sales, 
        CASE
            WHEN num_sales > COALESCE( LAG(num_sales) OVER(ORDER BY dt) , 0) 
            THEN 1
            ELSE 0
        END AS incr_days
    FROM sales
)

SELECT cte.dt 
FROM cte
WHERE cte.incr_days>0
OPTION (MAXRECURSION 1000);


-- Putting cte togethers
WITH cte_dates AS ( SELECT CAST('2025-01-01' AS DATE) AS dt
                    UNION ALL 
                    SELECT DATEADD(DAY, 1, dt) FROM cte_dates
                    WHERE dt < CAST('2025-01-07' AS DATE)
    ) ,
    cte_incr AS (   SELECT  dt, 
                    num_sales, 
                    CASE
                        WHEN num_sales > COALESCE( LAG(num_sales) OVER(ORDER BY dt) , 0) 
                        THEN 1
                        ELSE 0
                    END AS incr_days
                    FROM sales
    )

SELECT  cte_dates.dt, 
        COALESCE(sales.num_sales, LAG(sales.num_sales) OVER(ORDER BY cte_dates.dt)) AS cor_sales,
        COALESCE(cte_incr.incr_days, 1) AS cor_flag 
FROM cte_dates
LEFT JOIN sales
ON cte_dates.dt = sales.dt
LEFT JOIN cte_incr
ON cte_incr.dt = sales.dt
ORDER BY (cte_dates.dt) 
OPTION(MAXRECURSION 1000);

-- Refer of a cte to another cte

-- Putting cte togethers
WITH cte_dates AS ( SELECT CAST('2025-01-01' AS DATE) AS dt
                    UNION ALL 
                    SELECT DATEADD(DAY, 1, dt) FROM cte_dates
                    WHERE dt < CAST('2025-01-07' AS DATE)
    ) ,
    cte_incr AS (   SELECT  dt, 
                    num_sales, 
                    CASE
                        WHEN num_sales > COALESCE( LAG(num_sales) OVER(ORDER BY dt) , 0) 
                        THEN 1
                        ELSE 0
                    END AS incr_days
                    FROM sales
    ),
    cte_flag AS (   SELECT  cte_dates.dt, 
                            COALESCE(sales.num_sales, LAG(sales.num_sales) OVER(ORDER BY cte_dates.dt)) AS cor_sales,
                            COALESCE(cte_incr.incr_days, 1) AS cor_flag 
                    FROM cte_dates
                    LEFT JOIN sales
                    ON cte_dates.dt = sales.dt
                    LEFT JOIN cte_incr
                    ON cte_incr.dt = sales.dt
    )

    select COUNT(*) FROM cte_flag
    WHERE cor_flag>0
    --ORDER BY (cte_flag.dt) 
    OPTION(MAXRECURSION 1000);

-- improved logic

WITH cte_dates AS (
    SELECT CAST('2025-01-01' AS DATE) AS dt
    UNION ALL
    SELECT DATEADD(DAY,1,dt)
    FROM cte_dates
    WHERE dt < '2025-01-07'
),
sales_filled AS (
    SELECT d.dt,
           COALESCE(s.num_sales,
                    LAG(s.num_sales) OVER(ORDER BY d.dt)) AS cor_sales
    FROM cte_dates d
    LEFT JOIN sales s
        ON d.dt = s.dt
)
SELECT COUNT(*)
FROM (
    SELECT dt,
           cor_sales,
           CASE
                WHEN cor_sales > LAG(cor_sales) OVER(ORDER BY dt)
                THEN 1
                ELSE 0
           END AS incr_days
    FROM sales_filled
) t
WHERE incr_days > 0
OPTION (MAXRECURSION 1000);

-- generate dates w/o recursion
SELECT DATEADD(DAY, n, CAST('2025-01-01' AS DATE)) AS dt
FROM (
    SELECT TOP (7)
           ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS n
    FROM sys.all_objects
) t;


/*
        COUNT(dt) OVER( ORDER BY dt) AS incr_days
            WHERE num_sales > LAG(num_sales) OVER(ORDER BY dt)
*/