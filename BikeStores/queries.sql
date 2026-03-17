USE CompanyDB;

-- Find customers with no orders
SELECT TOP(10)  c.customer_id, 
                o.order_id
FROM sales.customers c
LEFT JOIN sales.orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
;

-- Find customers with most orders

SELECT TOP(1)   o.customer_id, 
                COUNT(*) AS n_ord
FROM sales.orders o
GROUP BY o.customer_id
ORDER BY n_ord DESC
;

-- Find gaps in sales dates

WITH dd AS (SELECT o.order_date AS od,
                    DATEDIFF (  DAY, 
                                COALESCE(LAG(o.order_date) OVER (ORDER BY o.order_date), o.order_date), 
                                o.order_date 
                    ) AS day_diff
            FROM sales.orders o
    )

SELECT  dd.od,
        dd.day_diff
FROM dd
WHERE dd.day_diff > 1
ORDER BY dd.day_diff DESC;
--ORDER BY dd.od;


-- Find longest streak of sales days

WITH streaks AS (SELECT o.order_date AS dt,
                        DATEDIFF(DAY, 
                                ROW_NUMBER() OVER (ORDER BY o.order_date) , 
                                o.order_date
                        ) AS grp
                FROM sales.orders o
    )
SELECT TOP(1) COUNT(*) AS streak_length
FROM streaks 
GROUP BY streaks.grp
ORDER BY streak_length DESC