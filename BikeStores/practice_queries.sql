USE CompanyDB
GO

-- 1. Find customers with no orders
SELECT  c.customer_id,
        c.last_name,
        c.first_name,
        o.order_id
FROM sales.customers c
LEFT JOIN sales.orders o
ON c.customer_id=o.customer_id
WHERE o.order_id IS NULL;

-- 2. Find customer with most orders
SELECT TOP 1  c.customer_id,
        COUNT(*) AS n_orders
FROM sales.customers c
LEFT JOIN sales.orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id
ORDER BY n_orders DESC
;
