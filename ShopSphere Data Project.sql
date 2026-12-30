/* PROJECT 1 
COMPANY - SHOPSPHERE 
TO DO ANALYSE CUSTOMER BEHAVIOUR , SALES PERFORMANCE , PRODUCT PERFORMANCE AND CUSTOMER RETENTION 
FIND TOTAL RECORD IN EVERY TABLE  -- COUNT 
CHECK DUPLICATE CUSTOMER EMAILS   -- GROUP BY . HAVING 
FIND MISING VALUES IN CUSTOMER DATA -- IS NULL
FIND CUSTOMER WHO NEVER ORDERD      -- LEFT JOIN 
FIND PRODUCTSS NEVER PURCHASED          -- NOT EXISTS
FIND INVALID OR INCOSISTENT RECORDS    -- WHERE 
FIND ORDER DISTRIBUTION BY STATUS     -- GROP BY , ORDER BY 
*/
CREATE DATABASE ShopSphere;
use ShopSphere;
SELECT COUNT(*) AS Total_customers from customers;
SELECT COUNT(*) AS Total_order_items from order_items;
SELECT COUNT(*) AS Total_orders from orders;
SELECT COUNT(*) AS Total_payments from payments ;
SELECT COUNT(*) AS Total_products from products;
SELECT COUNT(*) AS Total_returns from returns;

SELECT * FROM customers
LIMIT 6;
-- to check duplicate email counts 
SELECT email, COUNT(*) AS duplicate_count
from customers 
WHERE email IS NOT NULL 
group by email 
having count(*)>1;
-- to find missing values in customer data 
SELECT count(*) AS total_customersss ,
sum(case when email is Null then 1 
else 0 end) as missing_email ,
sum(case when city is null then 1 
else 0 end) as missing_city,
sum(case when age is null then 1 
else 0 end) as missing_age,
sum(case when acquisition_channel is null then 1 
else 0 end) as missing_chanels
from customers;
-- to find customer who never placed order 
SELECT 
c.customer_id,c.customer_name,c.city 
from customers c 
left join orders o 
     on c.customer_id=o.customer_id
where o.order_id is Null;
-- to find orders that never ordered 
SELECT p.product_id,p.product_name,p.category
from products p where not exists ( select 1 from order_items oi 
where oi.product_id = p.product_id);
-- to check invalid or incosistent records 
SELECT * FROM order_items
where quantity<=0;
SELECT * FROM products
where unit_price<=0
  or unit_cost<=0;
  SELECT * from order_items 
  where discount_pct <0
  or discount_pct>100;
  -- delivery date before order 
  select customer_id from  orders where delivery_date<order_date;
  -- to find no. of order by status 
  SELECT COUNT(*) AS total_orders from orders 
  group by order_status
  order by total_orders desc;
-- sales and business performance analysis
-- revenue from deliverd orders 
SELECT SUM(oi.line_total) As total_revenue 
from orders o 
join order_items oi 
on o.order_id=oi.order_id 
where o.order_status = "DELIVERED";
-- calculating monthly revenue 
select DATE_FORMAT(o.order_date , '%Y-%m') as MONTH , 
sum(oi.line_total) As monthly_revenue 
from orders o 
join order_items oi 
on o.order_id = oi.order_id 
where o.order_status = "DELIVERED" 
group by month
order by month;
-- to find the top 10 best selling quality product by quantity 
SELECT p.product_name,sum(oi.quantity) As units_sold 
from products p
join order_items oi 
on p.product_id = oi.product_id 
join orders o 
on oi.order_id = o.order_id 
where o.order_status = 'DELIVERED'
group by p.product_id,p.product_name 
order by units_sold DESC 
LIMIT 10;
-- to find top 10 product by revenue 
select p.product_name , sum(oi.line_total) AS total_revenue 
from products p 
join order_items oi 
on p.product_id = oi.product_id 
join orders o 
on oi.order_id = o.order_id 
where o.order_status = "DELIVERED"
group by p.product_id,p.product_name
order by total_revenue DESC 
limit 10;
-- to calculate average order value 
select AVG(order_revenue) as average_order_value 
FROM(select o.order_id , sum(oi.line_total) AS order_revenue 
from orders o 
join order_items oi 
on o.order_status = "DELIVERED"
group by o.order_id ) AS order_summary;
-- calculating profit by product  
select p.product_name , 
sum(oi.line_total - oi.quantity * p.unit_cost ) as total_profit 
from products p 
join order_items oi 
on p.product_id = oi.product_id 
join orders o 
on oi.order_id = o.order_id 
where o.order_status = "DELIVERED"
group by p.product_id , p.product_name 
order by total_profit DESC; 
-- customer analytics 
-- to find top 10 customers by total spending 
select c.customer_id,c.customer_name ,
sum(oi.line_total ) AS total_spending 
from customers c 
join orders o 
on c.customer_id=o.customer_id 
join order_items oi 
on o.order_id = oi.order_id 
where o.order_status = "DELIVERED" 
group by c.customer_id , c.customer_name 
order by total_spending DESC 
limit 10 ;
-- to find repeated customers 
select customer_id , count(*) as total_orders 
from orders 
where order_status = "DELIVERED "
group by customer_id 
having count(*)>1 ; 
-- hence it has no repeated customers only the once time one 

-- to calculate the customers who doesnt purchased recetnly 
select c.customer_id , c.customer_name , 
max(o.order_date) as last_purchase 
from customers c 
join orders o 
on c.customer_id = o.customer_id
where o.order_status = 'DELIVERED'
group by c.customer_id , c.customer_name 
having max(o.order_date ) < DATE_SUB(curdate(),INTERVAL 90 DAY ) ;

-- to find customer first purchase date 
select customer_id , min(order_date) as first_purchase_date 
from orders 
where order_status='DELIVERED'
group by customer_id ; 

-- rank producs b revenue wihin each category 
select category,product_name,product_revenue ,
rank() over(partition by category order by product_revenue desc ) as product_rank 
from( select p.category,p.product_name , sum(oi.line_total) as product_revenue 
from products p 
 join order_items oi 
 on p.product_id = oi.product_id 
 join orders o 
 on oi.order_id = o.order_id 
 where o.order_status = "DELIVERED"
 group by p.category , p.product_id , 
 p.product_name ) as product_sales ;
 
 -- to calculate month over revnue growth 
 with monthly_sales as ( select date_format(o.order_date , '%Y-%m') as month , 
 sum(oi.line_total) as revenue 
 from orders o 
 join order_items oi
on o.order_id = oi.order_id 
 where o.order_status = 'DELIVERED' 
 group by month ) , 
 growth as ( select month , revenue , lag(revenue) over ( order by month) as previous_revenue from monthly_sales
 )
 select month,revenue,previous_revenue, ROUND((revenue - previous_revenue)*100.00 / NULLIF(previous_revenue,0) , 2 ) as growth_percentage 
 from growth;
 
 -- 
 with customer_spending as ( select customer_id , sum(line_total) as total_spending
 from orders o 
 join order_items oi 
 on oi.order_id = o.order_id 
 where order_status = 'DELIVERED'
 group by customer_id) 
 select * from customer_spending where spending > 50000;
 
 -- a cte with a window function 0- top 3 products in each category 
 with product_sales as ( select p.product_id,p.product_name,p.category, sum(oi.line_total) as revenue
 from products p 
 join order_items oi 
 on oi.order_id = o.order_id 
 where o.order_status = 'DELIVERED'
 group by p.product_id,p.product_name , p.category 
 ) , 
 ranked_product as ( select * , row_number() over( partition by category order by revenue desc,
 product_id ) as rn 
 from product_sales ) 
 select* from ranked_products where rn<=3;