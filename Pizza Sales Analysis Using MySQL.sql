-- Retrieve the total number of orders placed.

select count(order_id) as total_orders from orders;

-- Calculate the total revenue generated from pizza sales.

SELECT  ROUND(SUM(order_details.quantity * pizzas.price),2) AS total_sales
FROM order_details JOIN pizzas ON order_details.pizza_id = pizzas.pizza_id;
    
-- Identify the highest-priced pizza.
 
SELECT pt.name, p.price FROM pizza_types pt
JOIN pizzas p ON pt.pizza_type_id = p.pizza_type_id ORDER BY p.price DESC LIMIT 1;

-- Identify the most common pizza size ordered.

SELECT p.size, COUNT(od.order_details_id) as order_count
FROM pizzas p JOIN order_details od ON p.pizza_id = od.pizza_id GROUP BY p.size order by order_count desc;

-- List the top 5 most ordered pizza types along with their quantities.

select pt.name, sum(od.quantity) as quantity from pizza_types pt join pizzas p on pt.pizza_type_id = p.pizza_type_id  
join order_details od on od.pizza_id = p.pizza_id group by pt.name order by quantity desc limit 5;

-- Join the necessary tables to find the total quantity of each pizza category ordered.

select pt.category, sum(od.quantity) as quantity from pizza_types pt join pizzas  p on pt.pizza_type_id=p.pizza_type_id 
join order_details od on od.pizza_id=p.pizza_id group by pt.category order by quantity desc;  

-- Determine the distribution of orders by hour of the day.

select hour(order_time) as hour, count(order_id) as order_count from orders group by hour; 

-- Join relevant tables to find the category-wise distribution of pizzas.

select category, count(name) from pizza_types group by category; 

-- Group the orders by date and calculate the average number of pizzas ordered per day.

select round(avg(quantity),0) from (select o.order_date, sum(od.quantity) as quantity 
from orders o join order_details od on o.order_id=od.order_id group by o.order_date) as order_quantity ;  

-- Determine the top 3 most ordered pizza types based on revenue.
SELECT pizza_types.name, sum(order_details.quantity * pizzas.price) AS revenue
FROM pizza_types
JOIN pizzas ON pizzas.pizza_type_id = pizza_types.pizza_type_id
JOIN order_details ON order_details.pizza_id = pizzas.pizza_id
GROUP BY pizza_types.name
ORDER BY revenue DESC
LIMIT 3; 

-- Calculate the percentage contribution of each pizza type to total revenue.
SELECT 
    pizza_types.category,
    ROUND(SUM(order_details.quantity * pizzas.price), 2) AS revenue
FROM pizza_types
JOIN pizzas 
    ON pizza_types.pizza_type_id = pizzas.pizza_type_id
JOIN order_details 
ON order_details.pizza_id = pizzas.pizza_id 
 GROUP BY pizza_types.category ORDER BY revenue DESC;

-- Analyse the cumulative revenue generated over time. 

select order_date, sum(revenue) over(order by order_date) as cum_revenue from 
(select o.order_date, sum(od.quantity * p.price) as revenue from order_details od join pizzas p 
on od.pizza_id = p.pizza_id join orders o on o.order_id=od.order_id group by o.order_date) as sales;

-- Determine the top 3 most ordered pizza types based on revenue for each pizza category.
select name,revenue,category from
(select category,name, revenue, rank() over(partition by category order by revenue desc) as rn from
(select pt.category, pt.name, sum((od.quantity) * p.price) as revenue from pizza_types pt join pizzas p 
on pt.pizza_type_id = p.pizza_type_id join order_details od on od.pizza_id = p.pizza_id 
group by pt.category, pt.name) as a) as b where rn<=3 ;


