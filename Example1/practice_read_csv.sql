DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
    order_id BIGINT PRIMARY KEY,
    customer_id BIGINT,
    order_date DATE,
    total_amount DECIMAL(10,2)
);

BULK INSERT CsvDB.dbo.orders 
FROM '../Orders.csv'  
WITH (
    Format = 'CSV',
    FieldQuote = '"',
    rowterminator = '\n',
    firstrow = 2
)  