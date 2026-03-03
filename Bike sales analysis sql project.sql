create database bike_sale;
use bike_sale;

CREATE TABLE brands (
brand_id INT PRIMARY KEY,
brand_name VARCHAR(30)
);

select * from brands;

CREATE TABLE categories(
category_id INT PRIMARY KEY,
category_name VARCHAR(30) NOT NULL
);

select* from categories;

CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(30),
    last_name VARCHAR(30),
    phone VARCHAR(20),
    email VARCHAR(50),
    street VARCHAR(30),
    city VARCHAR(40),
    state VARCHAR(10),
    zip_code VARCHAR(10)
);

select* from customers;
select count(customer_id) from customers;

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(255),
    brand_id INT,
    category_id INT,
    model_year INT,
    list_price DECIMAL(10,2),
    FOREIGN KEY (brand_id) REFERENCES brands(brand_id),
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);
select * from products;


CREATE TABLE stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(30) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(40),
    street VARCHAR(40),
    city VARCHAR(30),
    state VARCHAR(10),
    zip_code VARCHAR(10)
);

select * from stores;

CREATE TABLE stocks (
    store_id INT,
    product_id INT,
    quantity INT,
    PRIMARY KEY (store_id, product_id),
    FOREIGN KEY (store_id) REFERENCES stores(store_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

select * from stocks;
select count(store_id) from stocks;


CREATE TABLE staffs (
    staff_id INT PRIMARY KEY,
    first_name VARCHAR(30),
    last_name VARCHAR(30),
    email VARCHAR(50),
    phone VARCHAR(20),
    active TINYINT,
    store_id INT,
    manager_id INT,
    FOREIGN KEY (store_id) REFERENCES stores(store_id),
    FOREIGN KEY (manager_id) REFERENCES staffs(staff_id)
);

select * from staffs;

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_status INT,
    order_date DATE,
    required_date DATE,
    shipped_date DATE,
    store_id INT,
    staff_id INT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (store_id) REFERENCES stores(store_id),
    FOREIGN KEY (staff_id) REFERENCES staffs(staff_id)
);

select * from orders;

CREATE TABLE order_items (
    order_id INT,
    item_id INT,
    product_id INT,
    quantity INT,
    list_price DECIMAL(10,2),
    discount DECIMAL(4,2),
    PRIMARY KEY (order_id, item_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
select * from order_items;

-- 1. What is total sales?
select sum(quantity *list_price ) AS total_revenue
FROM order_items;

-- 2. Top 5 Selling Products
SELECT 
    p.product_name,
    SUM(oi.quantity) AS total_quantity
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_quantity DESC
LIMIT 5;

-- 3. Top 5 Revenue Generating Products
SELECT
p.product_name,
sum(oi.quantity * oi.list_price)AS revenue
FROM order_items oi
JOIN products p ON oi.product_id =p.product_id
GROUP BY p.product_name
ORDER BY revenue DESC
LIMIT 5;

-- 4 Revenue by Store
SELECT 
    s.store_name,
    SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS revenue
FROM orders o
JOIN stores s ON o.store_id = s.store_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY s.store_name
ORDER BY revenue DESC;

-- 5. Monthly Sales Trend
SELECT 
    YEAR(o.order_date) AS year,
    MONTH(o.order_date) AS month,
    SUM(oi.quantity * oi.list_price ) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY YEAR(o.order_date), MONTH(o.order_date)
ORDER BY year, month;

-- 6. Top Customers
SELECT 
    first_name,
    SUM(oi.quantity * oi.list_price ) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY first_name
ORDER BY total_spent DESC
LIMIT 5;

-- 7. Brand-wise Sales
SELECT 
    b.brand_name,
    SUM(oi.quantity * oi.list_price ) AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN brands b ON p.brand_id = b.brand_id
GROUP BY b.brand_name
ORDER BY revenue DESC;

-- 8. Low Stock Products
SELECT 
    p.product_name,
    s.quantity
FROM stocks s
JOIN products p ON s.product_id = p.product_id
WHERE s.quantity < 5
ORDER BY s.quantity;

-- 9 Store Performance Ranking
SELECT 
    s.store_name,
    SUM(oi.quantity * oi.list_price ) AS revenue,
    RANK() OVER (ORDER BY SUM(oi.quantity * oi.list_price ) DESC) AS store_rank
FROM orders o
JOIN stores s ON o.store_id = s.store_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY s.store_name;

-- 10 Which Products Have Highest Discount?
SELECT 
    p.product_name,
    AVG(oi.discount) * 100 AS avg_discount
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY avg_discount DESC
LIMIT 5;

