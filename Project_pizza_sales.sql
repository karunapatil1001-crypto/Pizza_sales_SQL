create database Pizza_sales ;

select * from[dbo].[orders$] ;
select * from[dbo].[pizza_types$];
select  * from [dbo].[pizzas$];
select * from [dbo].[order_details$];

--Basic:
--1.Retrieve the total number of orders placed.
select count(order_id) as totalnumber_orderplaced
from [dbo].[orders$];

--2.Calculate the total revenue generated from pizza sales.
select sum(quantity * price) as totalrevenue
from [dbo].[pizzas$] p
join [dbo].[order_details$] o
on o.pizza_id = p.pizza_id;

--3.Identify the highest-priced pizza.
select max(price)as highestpriced
from [dbo].[pizzas$];

--4.Identify the most common pizza size ordered.
select count(o.order_details_id) as ordercount ,p.size 
from [dbo].[pizzas$] p 
join[dbo].[order_details$] o
on o.pizza_id = p.pizza_id
group by size
order by count(o.order_details_id) Desc;

--5.List the  most ordered pizza types along with their quantities.
select  pt.name ,sum(od.quantity) as quantity
from [dbo].[pizza_types$] pt
join [dbo].[pizzas$] p
on pt.pizza_type_id = p.pizza_type_id 
join [dbo].[order_details$] od
on od.pizza_id =p.pizza_id
group by pt.name
order by quantity desc 

--Intermediate:
--Join the necessary tables to find the total quantity of each pizza ordered.
select pt.category , sum ( od.quantity ) as quantity 
from [dbo].[pizza_types$] pt 
join [dbo].[pizzas$] p 
on pt.pizza_type_id= p.pizza_type_id
join [dbo].[order_details$] od
on od.pizza_id=p.pizza_id
group by pt. category 
order by quantity desc ;


--Join relevant tables to find the category-wise distribution of pizzas.
select category , count(name) as name from [dbo].[pizza_types$]
group by category ;

--Group the orders by date and calculate the average number of pizzas ordered per day.
SELECT AVG(totalquantity) AS avgpizzaperday
FROM (
    SELECT o.date, SUM(od.quantity) AS totalquantity
    FROM [dbo].[orders$] o
    JOIN [dbo].[order_details$] od 
        ON od.order_id = o.order_id
    GROUP BY o.date
) AS order_quantity;

--Determine the top 3 most ordered pizza types based on revenue.
SELECT TOP 3 
    pt.name,
    SUM(od.quantity * p.price) AS revenue
FROM [dbo].[pizza_types$] pt
JOIN [dbo].[pizzas$] p
    ON p.pizza_type_id = pt.pizza_type_id
JOIN [dbo].[order_details$] od
    ON od.pizza_id = p.pizza_id
GROUP BY pt.name
ORDER BY revenue DESC;


--Advanced:
--Calculate the percentage contribution of each pizza type to total revenue.
select pt.category, round(sum(od.quantity*p.price)/ (select round(sum(od.quantity*p.price),2) as total_sales
from [dbo].[order_details$] od
join [dbo].[pizzas$] p
on p.pizza_id = od.pizza_id) * 100,2) as renvenue
from [dbo].[pizza_types$] pt
join [dbo].[pizzas$] p
on p.pizza_type_id = pt.pizza_type_id 
join [dbo].[order_details$] od 
on od.pizza_id = p.pizza_id
group by pt.category 
order by renvenue desc ;

--Analyze the cumulative revenue generated over time.
SELECT 
    sales.date,
    SUM(sales.revenue) OVER (ORDER BY sales.date) AS cum_revenue
FROM (
    SELECT 
        o.date,
        SUM(od.quantity * p.price) AS revenue
    FROM [dbo].[order_details$] od
    JOIN [dbo].[pizzas$] p 
        ON p.pizza_id = od.pizza_id 
    JOIN [dbo].[orders$] o
        ON o.order_id = od.order_id
    GROUP BY o.date
) AS sales;


--Determine the top 3 most ordered pizza types based on revenue for each pizza category.
select name , revenue from 
( select category , name , revenue ,rank() over (partition by category order by revenue desc) as rn 
from 
(select pt.category , pt.name , sum(od.quantity* p.price) as revenue 
from [dbo].[pizza_types$] pt
join [dbo].[pizzas$] p
on p.pizza_type_id=pt.pizza_type_id
join order_details$ od 
on od.pizza_id = p.pizza_id
group by pt.category ,pt.name) as a) as b
where rn >=3 ;

 
