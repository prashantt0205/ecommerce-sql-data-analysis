create database ecommerce_analysis;
use ecommerce_analysis;

create table customers (
customer_id int primary key,
customer_name varchar(100),
gender varchar(10),
age int,
city varchar(50),
state varchar(50),
signup_date date
);

create table products (
product_id int primary key,
product_name varchar(100),
category varchar(50),
price decimal(10,2),
cost_price decimal(10,2)
);

CREATE TABLE products (
product_id int primary key,
product_name varchar(100),
category varchar(50),
price decimal(10,2),
cost_price decimal(10,2)
);

CREATE TABLE orders (
order_id int primary key,
customer_id int,
order_date date,
order_status varchar(30),
foreign key (customer_id) references customers(customer_id)
);

CREATE TABLE order_items (
order_item_id int primary key,
order_id int,
product_id int,
quantity int,
selling_price decimal(10,2),
foreign key (order_id) references orders(order_id),
foreign key (product_id) references products(product_id)
);

CREATE TABLE payments (
payment_id int primary key,
order_id int,
payment_date date,
payment_method varchar(30),
payment_status varchar(30),
amount decimal(10,2),
foreign key (order_id) references orders(order_id)
);

CREATE TABLE returns (
return_id int primary key,
order_item_id int,
return_date date,
return_reason varchar(100),
foreign key (order_item_id) references order_items(order_item_id)
);

show tables;

-- we have imported 500 customer data in our customer tables

-- Q1. Display all customers from Mumbai.
select customer_name as customers_from_mumbai from customers
where city = 'mumbai';

-- Q2. Find customers older than 30.
select customer_name as customer_above_age30 , age from customers
where age > 30;

-- Q3. Count male and female customers.
select count(gender) as male_customers from customers
where gender = 'male';
select count(gender) as female_customers from customers
where gender = 'female';

-- Q4. Find the number of customers in each city.
select count(customer_name) as total_customer_in_a_city , city from customers 
group by city;

-- Q5. Find the 10 oldest customers
select customer_name, age, city from customers order by age desc
limit 10;

-- Q6. Find customers who registered after 1 January 2025
select customer_id, customer_name, signup_date from customers where signup_date > '2025-01-01';

-- Q7. Find the average age of all customers.
select avg(age) as avg_age_of_all_customers from customers;

-- Q8. Find the city having the highest number of customers.
select count(customer_name) as highest_in_city , city from customers
group by city
order by highest_in_city desc 
limit 1;

-- Q9. Find customers whose age is between 25 and 40.
select customer_name , age from customers
where age between '25' and '40' ;

-- Q10. Find customers whose names start with the letter 'A'.
select customer_name as name_starts_with_a from customers
where customer_name like 'A%';

-- Q11. Find the number of customers registered in each year.	
select year(signup_date) as cx_registered_each_year , count(*) as total_customers from customers
group by year(signup_date)
order by total_customers desc ;

-- we have imported 100 products in our products table
select * from products;
select count(*) as total_products from products;

-- check product category
select category , count(*) as total_products from products group by category order by total_products desc;

-- check profit per product
select product_name , price , cost_price , (price - cost_price) as profit_per_product from products ;

-- now we have imported 2000 order data in our orders table
select * from orders;
select count(*) as total_orders from orders;

-- check order status
select order_status , count(*) as total_orders from orders group by order_status;

-- check customer wise orders
select customer_id , count(*) as total_orders from orders group by customer_id order by total_orders desc;

-- which cx place the most order
select customer_id , count(order_id) as total_orders from orders group by customer_id
order by total_orders desc limit 1;

-- which month has the highest orders
select month(order_date) as month_of_order , count(order_id) as total_order_in_month from orders
group by month(order_date) order by total_order_in_month desc;

-- Find which month and year had the highest order volume.
select year(order_date) as most_ordered_year , month(order_date) as most_ordered_month ,
count(*) as total_orders from orders
group by year(order_date) , month(order_date) order by total_orders desc limit 1 ;

-- Find the top 5 cities that generate the highest number of orders.
select c.city , count(o.order_id) as total_orders from customers c left join orders o
on c.customer_id = o.customer_id
group by c.city order by total_orders limit 5;

-- now we are importing 4000 data in our order_items table
select * from order_items;
select count(*) as total_order_items from order_items;

-- check the number of products
select count(distinct product_id) as unique_products from order_items;

-- now we are importing 2000 payment records into our payments table
select * from payments;
select payment_status from payments;
select count(*) as total_payments from payments;
describe payments;

-- now we are importing 200 records into our retunrs table
select * from returns;
select return_reason from returns;
select count(*) as total_returns from returns;

-- verify the data
select 'customers' as table_name, COUNT(*) as total_records
from customers
union all
select 'products', COUNT(*)
from products
union all
select 'orders', COUNT(*)
from orders
union all
select 'order_items', COUNT(*)
from order_items
union all
select 'payments', COUNT(*)
from payments
union all
select 'returns', COUNT(*)
from returns;

-- Which 10 products generate the highest revenue?
describe products;
describe order_items;
select p.product_id , p.product_name , p.category , sum(oi.quantity * oi.selling_price) as total_revenue
from products p join order_items oi
on p.product_id = oi.product_id 
group by p.product_id , p.product_name , p.category order by total_revenue desc limit 10 ;

-- Which months generate the highest revenue?
select year(o.order_date) as order_year , month(o.order_date) as order_month , sum(oi.quantity * oi.selling_price)
as total_revenue 
from orders o join order_items oi
ON o.order_id = oi.order_id
where o.order_status = 'delivered'
group by year(o.order_date) , month(o.order_date)
order by total_revenue desc;

-- Which cities generate the highest revenue?
select c.city , sum(oi.quantity * oi.selling_price) as total_revenue from customers c join orders o
on c.customer_id = o.customer_id 
join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by c.city order by total_revenue desc limit 10;

-- Which 10 customers generate the highest revenue?
select c.customer_name , sum(oi.quantity * oi.selling_price) as total_revenue from customers c join orders o
on c.customer_id = o.customer_id
join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by c.customer_name
order by total_revenue desc limit 10;

-- Which product categories generate the highest revenu
select p.category , sum(oi.quantity * oi.selling_price) as total_revenue from products p
join order_items oi
on p.product_id = oi.product_id
group by p.category
order by total_revenue desc;

-- What percentage of orders are cancelled?
select count(*) as total_orders , 
sum(case
when order_status = 'cancelled' then 1 
else 0
end) as cancelled_orders ,
round(sum(case
when order_status = 'cancelled' then 1 
else 0
end) / count(*)  * 100 ,2) as cancelled_orders_percentage
from orders ; 

-- Which payment methods are most commonly used by customers?
select payment_method,
count(*) as total_transaction,
sum(amount) as total_amt_received_from_paymetsmodes from payments
group by payment_method
order by total_transaction desc;


-- What percentage of payments are successful, failed and pending
select
sum(
case
when payment_status = 'Success' then 1 else 0 end) as successful_payment ,
sum(
case
when payment_status = 'failed' then 1 else 0 end) as failed_payments ,
sum(
case
when payment_status = 'pending' then 1 else 0 end) as pending_payments ,
round(sum(
case
when payment_status = 'Success' then 1 else 0 end) / count(*) * 100 , 2) as successful_payment_percentage ,
round(sum(
case
when payment_status = 'failed' then 1 else 0 end) / count(*) * 100 , 2) as failed_payment_percentage ,
round(sum(
case
when payment_status = 'pending' then 1 else 0 end) / count(*) * 100 , 2) as pending_payment_percentage from payments;


-- What percentage of purchased items are returned by customers?
select count(oi.order_item_id) as total_order_items , count(r.return_id) as returned_items ,
round(count(r.return_id) * 100 / count(oi.order_item_id) , 2) as return_percentage
from order_items oi left join returns r
on oi.order_item_id = r.order_item_id ;


-- how many orders are Delivered, Shipped, Processing, and Cancelled?
select order_status , count(order_status) as total_order from orders 
group by order_status;


-- Which 10 products have been sold in the highest quantities?
select p.product_name as product_name , p.category , sum(oi.quantity) as quantity
from products p join order_items oi
on p.product_id = oi.product_id
group by p.product_id , p.product_name , p.category
order by quantity desc
limit 10;

-- How many orders does each customer place, on average, and which customers order most frequently?
select c.customer_id , c.customer_name , count(o.order_id) as total_orders from customers c
join orders o on c.customer_id = o.customer_id
group by c.customer_id , c.customer_name 
order by total_orders desc;
-- average per customer
select 
round(avg(total_orders),2) as average_orders_per_customers
from (select customer_id , count(order_id) as total_orders
from orders 
group by customer_id) as customer_orders;

-- Find all products whose price is higher than the average price of all products.
select avg(price) from products;

select product_id , product_name , category , price from products
where price > (select avg(price) from products)
order by price desc;

-- Using CTE (Common Table Expression.) Find the top 10 customers who generated the highest revenue.
with customer_revenue as
( select c.customer_id , c.customer_name , sum(oi.quantity * oi.selling_price) as total_revenue from customers c
join orders o on c.customer_id = o.customer_id
join order_items oi on o.order_id = oi.order_id 
where o.order_status = 'Delivered'
group by c.customer_id , c.customer_name
)
select * from customer_revenue 
order by total_revenue desc
limit 10;

-- Find the top 10 customers who generated the highest revenue using multiple CTEs.
with customer_revenue as (
select c.customer_id , c.customer_name , sum(oi.quantity * oi.selling_price) as total_revenue
from customers c join orders o
on c.customer_id = o.customer_id
join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'Delivered'
group by c.customer_id , c.customer_name ) ,

top_10_customer as(
select * from customer_revenue 
order by total_revenue desc
limit 10)

select * from top_10_customer;

-- Rank all customers based on their total revenue, from highest to lowest , use window function row_number()
with customer_revenue as (
select c.customer_id , c.customer_name , sum(oi.quantity * oi.selling_price) as total_revenue
from customers c join orders o
on c.customer_id = o.customer_id
join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'Delivered'
group by c.customer_id , c.customer_name ) 
select customer_id, customer_name, total_revenue,
row_number() over (order by total_revenue desc) as customer_rank
from customer_revenue;

-- Rank all customers based on their total revenue, giving the same rank to customers with equal revenue.
with customer_revenue as (
select c.customer_id , c.customer_name , sum(oi.quantity * oi.selling_price) as total_revenue
from customers c join orders o
on c.customer_id = o.customer_id
join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'Delivered'
group by c.customer_id , c.customer_name ) 
select customer_id, customer_name, total_revenue,
rank() over (order by total_revenue desc) as customer_rank
from customer_revenue;

-- Rank all customers based on their total revenue using DENSE_RANK().
with customer_revenue as (
select c.customer_id , c.customer_name , sum(oi.quantity * oi.selling_price) as total_revenue
from customers c join orders o
on c.customer_id = o.customer_id
join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'Delivered'
group by c.customer_id , c.customer_name ) 
select customer_id , customer_name , total_revenue , 
dense_rank() over(order by total_revenue desc) as customer_rank
from customer_revenue;

-- Find the top 3 products by revenue within each product category.
with product_revenue as (
select p.product_id , p.product_name , p.category , sum(oi.quantity * oi.selling_price) as total_revenue 
from products p join order_items oi
on p.product_id = oi.product_id
join orders o
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by p.product_id , p.product_name , p.category ),

product_ranking as (
select * ,
row_number() over(partition by category order by total_revenue desc) as product_rank 
from product_revenue)

select * from product_ranking
where product_rank <= 3;

-- Compare monthly revenue with the previous month's revenue using our e-commerce database.
with monthly_revenue as (
select month(o.order_date) as sales_month , year(o.order_date) as sales_year , 
sum(oi.quantity * oi.selling_price) as total_revenue
from orders o join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by year(o.order_date) , month(o.order_date))

select sales_year , sales_month , total_revenue,
lag(total_revenue) over(order by sales_year , sales_month) as previous_month_revenue
from monthly_revenue;

-- Compare each month's revenue with the following month's revenue.
with monthly_revenue as (
select month(o.order_date) as sales_month , year(o.order_date) as sales_year , 
sum(oi.quantity * oi.selling_price) as total_revenue
from orders o join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by year(o.order_date) , month(o.order_date))

select sales_year , sales_month , total_revenue,
lead(total_revenue) over(order by sales_year , sales_month) as previous_month_revenue
from monthly_revenue;

-- Calculate monthly revenue and the cumulative revenue for delivered orders.
with monthly_revenue as (
select month(o.order_date) as sales_month , year(o.order_date) as sales_year , 
sum(oi.quantity * oi.selling_price) as total_revenue
from orders o join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by year(o.order_date) , month(o.order_date))

select sales_year , sales_month , total_revenue , 
sum(total_revenue) over(order by sales_year, sales_month) as running_total
from monthly_revenue;

-- Calculate monthly revenue and its 3-month moving average for delivered orders.
-- A moving average calculates the average of a fixed number of consecutive rows
with monthly_revenue as (
select month(o.order_date) as sales_month , year(o.order_date) as sales_year , 
sum(oi.quantity * oi.selling_price) as total_revenue
from orders o join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by year(o.order_date) , month(o.order_date))

select sales_year , sales_month , total_revenue ,
avg(total_revenue) over(order by sales_year , sales_month
rows between 2 preceding and current row ) as movinfaverageof3rows
from monthly_revenue;

-- Month-over-Month (MoM) Revenue Growth
-- MoM growth tells us how much revenue has increased or decreased compared to the previous month.
-- Calculate monthly revenue, previous month's revenue, 
-- and month-over-month revenue growth percentage for delivered orders
-- MoM formula : current month revenue - previous month revenue / previous month revenue * 100

with monthly_revenue as (
select year(o.order_date) as sales_year , month(o.order_date) as sales_month ,
sum(oi.quantity * oi.selling_price) as total_revenue 
from orders o join order_items oi
on o.order_id = oi.order_id 
where o.order_status = 'delivered'
group by year(o.order_date) , month(o.order_date)) ,

previous_revenue as(
select sales_year , sales_month , total_revenue ,
lag(total_revenue) over(order by sales_year , sales_month) as previous_month_revenue from monthly_revenue) 

select sales_year , sales_month , total_revenue , previous_month_revenue ,
round(
        (total_revenue - previous_month_revenue)
        * 100.0 / NULLIF(previous_month_revenue, 0),
        2
    ) as mom_growth_percentage 
    
from previous_revenue;

-- Divide customers into three groups based on their total spending
-- 1. High Value – customers who spent more than ₹10,000.
-- 2. Medium Value – customers who spent between ₹5,000 and ₹10,000.
-- 3. Low Value – customers who spent less than ₹5,000.
with customer_revenue as(
select c.customer_id , c.customer_name , sum(oi.quantity * oi.selling_price) as total_revenue
from customers c join orders o
on c.customer_id = o.customer_id
join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'delivered'
group by c.customer_id , c.customer_name)

select customer_id , customer_name , total_revenue ,
case
when total_revenue > 10000 then 'high value'
when total_revenue between 5000 and 10000 then 'medium value'
when total_revenue < 5000 then 'low value'
else 'nothing'
end as customer_segment 
from customer_revenue;

-- First and Last Purchase Analysis
-- We want to identify:
-- - When did each customer make their first purchase?
-- - When did each customer make their most recent purchase?
-- - How many days have passed since their last purchase?

select c.customer_id , c.customer_name , min(o.order_date) as earliest_purchase_date ,
max(o.order_date) as latest_purchase_date , count(o.order_id) as total_orders ,
datediff(curdate(),max(o.order_date)) as days_since_last_purchase
from customers c join orders o
on c.customer_id = o.customer_id
group by c.customer_id , c.customer_name 
order by total_orders;

-- find cx who have completed since their last purchase
select c.customer_id , c.customer_name , min(o.order_date) as earliest_purchase_date ,
max(o.order_date) as latest_purchase_date , count(o.order_id) as total_orders ,
datediff(curdate(),max(o.order_date)) as days_since_last_purchase
from customers c join orders o
on c.customer_id = o.customer_id
group by c.customer_id , c.customer_name 
having datediff(curdate(),max(o.order_date)) > 60
order by total_orders;

-- An e-commerce company wants to identify its three highest-revenue products in every category.
with product_revenue as(
select p.product_id , p.product_name , p.category , 
sum(oi.quantity * oi.selling_price) as product_revenue
from products p join order_items oi
on p.product_id = oi.product_id
join orders o
on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by p.product_id , p.product_name , p.category) ,

product_ranking as(
select*, 
row_number() over(partition by category
order by product_revenue desc) as product_rank from product_revenue)
select * from product_ranking
where product_rank <= 3 ;

-- The e-commerce company wants to identify its most valuable customers.
-- Find the top 10 customers based on total revenue, and display:
-- 1. Customer ID
-- 2. Customer name
-- 3. Total orders
-- 4. Total revenue
-- 5. Customer rank
with total_revenue as(
select c.customer_id , c.customer_name , count(distinct o.order_id) as total_orders ,
sum(oi.quantity * oi.selling_price) as total_revenue
from customers c join orders o
on c.customer_id = o.customer_id
join order_items oi
on oi.order_id = o.order_id
where o.order_status = 'delivered'
group by c.customer_id , c.customer_name),

customer_ranking as (
select customer_id , customer_name , total_orders , total_revenue ,
dense_rank() over(order by total_revenue desc) as customer_rank from total_revenue
)

select * from customer_ranking 
where customer_rank <=10
order by customer_rank;






