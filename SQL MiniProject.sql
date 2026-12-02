-- ==========================================

-- ------------ SQL MiniProject ----------------

-- ---- Name: Kriti  Tiwari
-- ---- Batch: Data Analytics Course (#02001) 
-- ---- Project: Mini Project SQL
-- ---- Submission Date: 13 June 2026

-- --------------------------------------------

Create database MiniP;
use MiniP;

CREATE TABLE customer ( 
    customer_id INT PRIMARY KEY AUTO_INCREMENT, 
    name VARCHAR(100) NOT NULL, 
    email VARCHAR(100) NOT NULL UNIQUE, 
    phone VARCHAR(15), 
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP 
); 


Select * from customer;

CREATE TABLE products ( 
    product_id INT PRIMARY KEY AUTO_INCREMENT, 
    name VARCHAR(100) NOT NULL, 
    category VARCHAR(50) NOT NULL, 
    price DECIMAL(10,2) NOT NULL, 
    stock_quantity INT NOT NULL DEFAULT 0, 
    added_on DATETIME DEFAULT CURRENT_TIMESTAMP );

select * from products;


CREATE TABLE orders ( 
    order_id INT PRIMARY KEY AUTO_INCREMENT, 
    customer_id INT, 
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP, 
    status VARCHAR(20) DEFAULT 'Pending', 
    total_amount DECIMAL(10,2), 
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id) );
    
select * from orders;

CREATE TABLE order_items ( 
    order_item_id INT PRIMARY KEY AUTO_INCREMENT, 
    order_id INT, 
    product_id INT, 
    quantity INT NOT NULL CHECK (quantity > 0), 
    item_price DECIMAL(10,2) NOT NULL, 
    FOREIGN KEY (order_id) REFERENCES orders(order_id), 
    FOREIGN KEY (product_id) REFERENCES products(product_id) );
    
    select * from order_items;
 
 CREATE TABLE payments ( 
    payment_id INT PRIMARY KEY AUTO_INCREMENT, 
    order_id INT, 
    payment_date DATETIME DEFAULT CURRENT_TIMESTAMP, 
    amount_paid DECIMAL(10,2) NOT NULL CHECK (amount_paid > 0), 
    method VARCHAR(20) NOT NULL, 
    FOREIGN KEY (order_id) REFERENCES orders(order_id) );
    
select * from payments;

CREATE TABLE product_reviews ( 
review_id INT PRIMARY KEY AUTO_INCREMENT, 
product_id INT, 
customer_id INT, 
rating INT NOT NULL, 
review_text TEXT, 
review_date DATETIME DEFAULT CURRENT_TIMESTAMP, 
FOREIGN KEY (product_id) REFERENCES products(product_id), 
FOREIGN KEY (customer_id) REFERENCES customer(customer_id) );
    
select * from product_reviews;

-- ================================================================

-- LEVEL: 1 Basics

-- ================================================================

--  1. Retrieve customer names and emails for email marketing 
select name , email
from customer;

-- 2. View complete product catalog with all available details 
select * from products;

-- 3. List all unique product categories
select distinct category
from products;

-- 4. Show all products priced above ₹1,000 
select * from products
where price > 1000;

-- 5. Display products within a mid-range price bracket (₹2,000 to ₹5,000) 
select * from products 
where price between 2000 and 5000;

-- 6. Fetch data for specific customer IDs (e.g., 3, 7 , 12 from loyalty program list) 
select * from customer
where customer_id in (3, 7, 12);

-- 7. Identify customers whose names start with the letter ‘A’
select * from customer
where name like 'A%';

-- 8. List electronics products priced under ₹3,000 
select * from products
where category = 'electronics'
and price < 3000;

-- 9. Display product names and prices in descending order of price 
select name, price 
from products
order by price desc;

-- 10. Display product names and prices, sorted by price and then by name 
select name, price 
from products
order by price desc, name asc;

-- =====================================================================

-- LEVEL: 2 Filtering and Formatting 

-- =======================================================================

-- 1. Retrieve orders where customer information is missing 
select * from orders
where customer_id is null;

-- 2. Display customer names and emails using column aliases for frontend readability 
select name as "Customer Name", email as "Email Address"
from customer;

-- 3. Calculate total value per item ordered by multiplying quantity and item price
select order_item_id, 
order_id,
product_id,
quantity, 
item_price,
quantity * item_price as total_item_value
from order_items;

-- 4. Combine customer name and phone number in a single column
SELECT CONCAT(name, ' – ', COALESCE(phone, 'No Phone')) AS customer_contact
FROM customer;

-- 5. Extract only the date part from order timestamps for date-wise reporting
select order_id,
    date(order_date) as order_date_only,
    status,
    total_amount
from orders;

-- 6. List products that do not have any stock left
select * from products
where stock_quantity = 0;

-- ======================================================

-- LEVEL: 3  Aggregations

-- ======================================================

-- 1. Count the total number of orders placed 
select count(*) as total_orders
from orders;

-- 2. Calculate the total revenue collected from all orders 
select sum(total_amount) as total_revenue
from orders;

-- 3. Calculate the average order value
select avg(total_amount) as avg_ord_value
from orders;

-- 4. Count the number of customers who have placed at least one order
select COUNT(distinct customer_id) AS active_customers
from orders;

-- 5. Find the number of orders placed by each customer 
select customer_id, count(*) as order_count
from orders
group by customer_id
order by order_count desc;

-- 6. Find total sales amount made by each customer
select customer_id, sum(total_amount) As total_spent
from orders
group by customer_id
order by total_spent desc;

-- 7. List the number of products sold per category
select p.category, sum(oi.quantity) as total_units_sold
from order_items oi
join products p ON oi.product_id = p.product_id
group by p.category
order by total_units_sold desc;

-- 8. Find the average item price per category
select p.category, round(avg(oi.item_price), 2) as avg_item_price
from order_items oi
join products p on oi.product_id = p.product_id
group by p.category
order by avg_item_price desc;

-- 9. Show number of orders placed per day 
select date (order_date) as order_day, count(*) as orders_placed
from orders
group by date (order_date)
order by order_day;

-- 10. List total payments received per payment method 
select method, sum(amount_paid) as total_received
from payments
group by method
order by total_received desc;

-- ====================================================

-- LEVEL: 4  Multi-Table Queries (JOINS)

-- ====================================================

-- 1. Retrieve order details along with the customer name (INNER JOIN) 
select o.order_id,
       c.name as customer_name,
       o.order_date,
       o.status,
       o.total_amount
from orders as o
inner join customer c 
on o.customer_id = c.customer_id;

-- 2. Get list of products that have been sold (INNER JOIN with order_items)
select distinct p.product_id, p.name, p.category, p.price
from products as p
inner join order_items oi on p.product_id = oi.product_id;

-- 3. List all orders with their payment method (INNER JOIN) 
select o.order_id,
       o.order_date,
       o.status,
       o.total_amount,
       pay.method,
       pay.amount_paid
from orders as o
inner join payments pay on o.order_id = pay.order_id;

-- 4. Get list of customers and their orders (LEFT JOIN) 
select c.customer_id,
       c.name,
       o.order_id,
	   o.order_date,
	   o.status
from customer as c
left join orders o on c.customer_id = o.customer_id;

-- 5. List all products along with order item quantity (LEFT JOIN)
select p.product_id,
       p.name,
	   p.category,
       coalesce(sum(oi.quantity), 0) as total_quantity_ordered
from products p
left join order_items oi 
on p.product_id = oi.product_id
group by p.product_id, p.name, p.category;

-- 6. List all payments including those with no matching orders (RIGHT JOIN)
select pay.payment_id,
       pay.amount_paid,
       pay.method,
       o.order_id,
	   o.status
from orders as o
right join payments pay 
on o.order_id = pay.order_id;

-- 7. Combine data from three tables: customer, order, and payment
select
    c.customer_id,
    c.name as customer_name,
    o.order_id,
    o.order_date,
    o.status,
    pay.payment_id,
    pay.amount_paid,
    pay.method
from customer as c
inner join orders as o
on c.customer_id = o.customer_id
inner join payments pay 
on o.order_id = pay.order_id;

-- ===========================================

-- Level 5: Subqueries (Inner Queries) 

-- ===========================================

-- 1. List all products priced above the average product price 
select * from products
where price > (select avg(price) from products);

-- 2. Find customers who have placed at least one order
select * from customer
where customer_id in (select distinct customer_id from orders);

-- 3. Show orders whose total amount is above the average for that customer
select * from orders as o
where total_amount > (select avg(o2.total_amount)
    from orders o2
    where o2.customer_id = o.customer_id);
    
-- 4. Display customers who haven’t placed any orders
select *
from customer
where customer_id not in (select distinct customer_id
    from orders
    where customer_id is not null);
    
-- 5. Show products that were never ordered
select *
from products
where product_id not in (select distinct product_id from order_items);

-- 6. Show highest value order per customer 
select * from orders o
where total_amount = (
    select max(o2.total_amount)
    from orders o2
    where o2.customer_id = o.customer_id);
    
-- 7. Highest Order Per Customer (Including Names)
select
    c.customer_id,
    c.name as customer_name,
    o.order_id,
    o.total_amount as highest_order_amount,
    o.order_date
from customer as c
inner join orders o on c.customer_id = o.customer_id
    where o.total_amount = (
    select max(o2.total_amount)
    from orders o2
  where o2.customer_id = o.customer_id)
order by o.total_amount desc;

-- ======================================================

-- LEVEL: 6 : Set Operations 

-- ======================================================

-- 1. List all customers who have either placed an order or written a product review 
SELECT customer_id FROM orders
UNION
SELECT customer_id FROM product_reviews;

-- With names:
SELECT DISTINCT c.customer_id, c.name
FROM customer c
WHERE c.customer_id IN (SELECT customer_id FROM orders)
   OR c.customer_id IN (SELECT customer_id FROM product_reviews);

-- Q2. List customers who have BOTH placed an order AND written a review
--     (INTERSECT is not supported in MySQL – using JOIN / subquery workaround)
SELECT DISTINCT c.customer_id, c.name
FROM customer c
WHERE c.customer_id IN (SELECT DISTINCT customer_id FROM orders WHERE customer_id IS NOT NULL)
  AND c.customer_id IN (SELECT DISTINCT customer_id FROM product_reviews);

-- Alternative using JOIN:
SELECT DISTINCT c.customer_id, c.name
FROM customer as c
INNER JOIN orders as o          
ON c.customer_id = o.customer_id
INNER JOIN product_reviews r ON c.customer_id = r.customer_id;
