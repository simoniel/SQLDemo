USE TestDB;

DROP TABLE IF EXISTS products;

-- create a product table
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    category VARCHAR (255),
    price FLOAT
);

INSERT INTO products(product_id, category, price) 
VALUES 
    (1, 'bike', 100 ),
    (2, 'bike', 150 ),
    (3, 'bike', 120 ),
    (4, 'helmet', 40 ),
    (5, 'helmet', 60 );

INSERT INTO products(product_id, category, price) 
VALUES 
    (6, 'bike', 50),
    (7, 'bike', 250),
    (8, 'helmet', 70),
    (9, 'helmet', 30);

-- create table orders

DROP TABLE IF EXISTS orders;


CREATE TABLE orders(
    order_id INT PRIMARY KEY,
    customer_id VARCHAR(10),
    order_date DATE,
    amount FLOAT
);

INSERT INTO orders(order_id, customer_id, order_date, amount)
VALUES 
    (1, 'A', '2025-01-01', 100),
    (2, 'A', '2025-01-05', 50),
    (3, 'B', '2025-01-02', 80),
    (4, 'A', '2025-01-10', 70);


-- create table purchases

DROP TABLE IF EXISTS purchases;

CREATE TABLE purchases (
    customer_id VARCHAR(10),
    dt DATE,
    purchased INT
);

INSERT INTO purchases (customer_id, dt, purchased)
VALUES
    ('A', '2025-01-01', 1),
    ('A', '2025-01-03', 1),
    ('A', '2025-01-04', 0),
    ('A', '2025-01-05', 1),
    ('A', '2025-01-06', 1),
    ('B', '2025-01-01', 1),
    ('B', '2025-01-02', 1),
    ('B', '2025-01-03', 1);


-- create table store

DROP TABLE IF EXISTS stores;

CREATE TABLE stores(
    store VARCHAR(10),
    product VARCHAR(100),
    sales FLOAT
);

INSERT INTO stores(store, product, sales)
VALUES
    ('A', 'bike', 100),    
    ('A', 'helmet', 50),    
    ('B', 'bike', 100);


-- create table dates

DROP TABLE IF EXISTS dates;

CREATE TABLE dates(
    dt DATE,
    sales FLOAT
);

INSERT INTO dates(dt, sales)
VALUES
    (CAST('Jan 1 2025' AS DATE), 100),
    (CAST('Jan 3 2025' AS DATE), 150),
    (CAST('Jan 4 2025' AS DATE), 200),
    (CAST('Jan 6 2025' AS DATE), 50),
    (CAST('Jan 8 2025' AS DATE), 80),
    (CAST('Jan 9 2025' AS DATE), 300);

-- crete table customers

DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    id INT,
    email VARCHAR(100),
    first_name VARCHAR(100)
);

INSERT INTO customers (id, email, first_name)
VALUES
    (1, 'a@test.com', 'Alice'),
    (2, 'b@test.com', 'Bob'),
    (3, 'a@test.com', 'Alice'),
    (4, 'c@test.com', 'Charlie'),
    (5, 'b@test.com', 'Bob');
