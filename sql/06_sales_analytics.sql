 
/* Write a query that returns:
Region
Total sales
Total profit
Total quantity sold
Number of distinct orders
Sort by total sales, highest first. */

select region, sum(sales) as Total_sales, sum(profit) as total_profit, sum(quantity) as Total_quantity_sold, count(distinct order_id) as Total_orders
from sales 
group by region
order by total_sales desc;



/*
Write a query returning:
Category
Total sales
Total profit
Profit margin percentage
*/

with x as (
select category, sum(sales) as total_sales, sum(profit) as total_profit 
from sales
group by category)
select category, total_sales, total_profit, (total_profit/total_sales*100) as profit_margin
from x
order by profit_margin desc;


/*
Management wants to identify the ten highest-revenue products.
Return:
Product ID
Product Name
Total sales
Total profit
Total quantity sold
Sort by total sales descending and return only ten results.
*/

select product_id, product_name, sum(sales) as total_sales, sum(profit) as total_profit, sum(quantity) as total_quantity_sold
from sales
group by product_name, product_id
order by total_sales desc
limit 10;


/*
Management wants to understand how sales change over time.
Write a query returning:
Year and month.
Total monthly sales.
Total monthly profit.
Previous month's sales.
Month-over-month sales growth percentage.
*/


with x as (
select month(order_date) as Month, year(order_date) as year, sum(sales) as total_sales,
sum(profit) as total_profit, lag(sum(sales) ) over (order by year(order_date), month(order_date)  ) as last_month_sale
from sales
group by year, month)
select Month, year, total_sales, total_profit, last_month_sale, 
((total_sales - last_month_sale)/nullif(last_month_sale, 0) * 100) as Month_over_month_sales_growth
from x
order by year, month asc;


/*
Management wants to identify the strongest product categories within each region.
Return:
Region.
Category.
Total sales.
Rank within the region based on total sales.
*/

select region, category, sum(sales) as total_sales,
dense_rank() over (partition by region order by sum(sales) desc) as rank_in_region
from sales
group by region, category
order by region, rank_in_region;
;


/*
Management wants to identify its ten highest-revenue customers.
Return:
Customer ID.
Customer Name.
Total sales.
Total profit.
Number of distinct orders.
Revenue rank.
*/


with x as (
select customer_id, customer_name, sum(sales) as total_sales, sum(profit) as total_profit,
count(distinct order_id) as total_orders, dense_rank() over(order by sum(sales) desc) as revenue_rank
from sales
group by customer_name, customer_id
)
select * from x 
where revenue_rank <= 10
order by revenue_rank, customer_id;