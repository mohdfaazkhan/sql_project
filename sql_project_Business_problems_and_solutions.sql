-- 1. Find Top 3 outlets by cuisine type without using limit and top function.

SELECT *
FROM (
    
    SELECT 
       Restaurant_id,
       Cuisine,

        ROW_NUMBER() OVER (
            PARTITION BY Cuisine
            ORDER BY Restaurant_id DESC
        ) AS rn

    FROM orders

    GROUP BY Restaurant_id,Cuisine

) t
WHERE rn <= 3;

-- 2. Find the daily new customer count from the launch date(everyday how many new customers are we acquiring).

WITH first_orders AS (
SELECT Customer_code,
date(MIN(Placed_at)) AS first_order_date
    FROM orders
    GROUP BY Customer_code
)
SELECT 
    first_order_date AS order_date,
    COUNT(Customer_code) AS new_customers,
    sum(COUNT(Customer_code) AS new_customerss
FROM first_orders
GROUP BY first_order_date
ORDER BY first_order_date;


-- 3 . count of all the user who were acquired in jan 2025 and only placed one order in jan and did not place any other order.

with cte as 
(select Customer_code, date(min(Placed_at))as first_order, count(*)as total_count
from orders
group by Customer_code)
select count(Customer_code)
from cte
where first_order>='2025-01-01'
and first_order<'2025-02-01'
and total_count = 1

-- 4. List all the customers with no order in the last 7 days but were acquired one month ago with their first order on promo.

WITH cte AS (
    SELECT 
        Customer_code,
        DATE(MIN(Placed_at)) AS first_order,
        DATE(MAX(Placed_at)) AS last_order
    FROM orders
    GROUP BY Customer_code
)
SELECT 
    cte.Customer_code
FROM cte
INNER JOIN orders o
    ON cte.Customer_code = o.Customer_code
   AND DATE(o.Placed_at) = cte.first_order
WHERE cte.last_order < CURRENT_DATE - INTERVAL 7 DAY
  AND cte.first_order < CURRENT_DATE - INTERVAL 1 MONTH
  AND o.Promo_code_Name IS NOT NULL;

-- 5. Growth team is planning to create a trigger that will target customers after their every third order with a personalized communication and they have asked you to create a query for this. 
select * from (
select Customer_code,Order_id,Placed_at,
row_number()over(partition by Customer_code order by Placed_at )as rn
 from orders)t
 where rn%3=0

-- 6 . List customers who placed more than 1 order and all their orders on a promo only. 

select Customer_code, count(*)as no_of_orders, count(Promo_code_Name)
from orders
group by Customer_code
having count(*)>1 and count(*)=count(Promo_code_Name)
 
 -- 7 . What percent of customers were organically aquired in jan 2025.(placed their first order without promo code). 

with cte as(
select *, row_number()over(partition by Customer_code order by Placed_at)as rn
from orders
where month(Placed_at)=1)
select count(case when rn =1 and Promo_code_Name is null then Customer_code end)*100.0/count(distinct Customer_code)
from cte


