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
