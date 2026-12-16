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

