-- Q.1
-- Write a query to find the top 3 most frequently ordered dishes by customer called "Onveer Pandit" in the last 1 year.

SELECT
    customer_name,
    dishes,
    total_orders
FROM
	(SELECT
        c.customer_id,
        c.customer_name,
        o.order_item AS dishes,
        COUNT(*) AS total_orders,
        DENSE_RANK() OVER (
            ORDER BY COUNT(*) DESC
        ) AS `rank`
    FROM orders AS o
    JOIN customers AS c
        ON c.customer_id = o.customer_id
    WHERE o.order_date >= CURRENT_DATE - INTERVAL 1 YEAR
      AND c.customer_name = 'Onveer Pandit'
    GROUP BY
        c.customer_id,
        c.customer_name,
        o.order_item
    ORDER BY total_orders DESC
) AS t1
WHERE `rank` <= 3;

-- Q.2
-- Identify the time slots during which the most orders are placed, based on 2-hour intervals.

SELECT
    CASE
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 0 AND 1 THEN '00:00 - 02:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 2 AND 3 THEN '02:00 - 04:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 4 AND 5 THEN '04:00 - 06:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 6 AND 7 THEN '06:00 - 08:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 8 AND 9 THEN '08:00 - 10:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 10 AND 11 THEN '10:00 - 12:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 12 AND 13 THEN '12:00 - 14:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 14 AND 15 THEN '14:00 - 16:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 16 AND 17 THEN '16:00 - 18:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 18 AND 19 THEN '18:00 - 20:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 20 AND 21 THEN '20:00 - 22:00'
        WHEN EXTRACT(HOUR FROM order_time) BETWEEN 22 AND 23 THEN '22:00 - 00:00'
    END AS time_slot,
    COUNT(order_id) AS order_count
FROM orders
GROUP BY time_slot
ORDER BY order_count DESC;

SELECT
    FLOOR(HOUR(order_time) / 2) * 2 AS start_time,
    FLOOR(HOUR(order_time) / 2) * 2 + 2 AS end_time,
    COUNT(*) AS total_orders
FROM orders
GROUP BY
    start_time,
    end_time
ORDER BY total_orders DESC;



-- Q.3 Order Value Analysis
-- Question: Find the average order value per customer who has placed more than 750 orders.
-- Return customer_name and AOV (average order value).

SELECT
    c.customer_name,
    AVG(o.total_amount) AS aov
FROM orders AS o
JOIN customers AS c
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.customer_name
HAVING COUNT(o.order_id) > 20
ORDER BY aov DESC;



-- Q.4 High-Value Customers
-- Question: List the customers who have spent more than 100K in total on food orders.
-- Return customer_name and customer_id.

SELECT
    c.customer_id,
    c.customer_name,
    SUM(o.total_amount) AS total_spent
FROM orders AS o
JOIN customers AS c
    ON c.customer_id = o.customer_id
GROUP BY
    c.customer_id,
    c.customer_name
HAVING SUM(o.total_amount) > 100000
ORDER BY total_spent DESC;

-- Q. 5 Rank restaurants within each city by their total revenue

SELECT
    r.city,
    r.restaurant_name,
    SUM(o.total_amount) AS revenue,
    RANK() OVER (
        PARTITION BY r.city
        ORDER BY SUM(o.total_amount) DESC
    ) AS `rank`
FROM orders AS o
JOIN restaurants AS r
    ON r.restaurant_id = o.restaurant_id
GROUP BY r.city, r.restaurant_name
ORDER BY r.city, revenue DESC;

-- Q. 6 Find the highest-revenue restaurant in each city,
-- then rank those top restaurants globally by revenue.

WITH ranked_restaurants AS (
    SELECT
        r.city,
        r.restaurant_name,
        SUM(o.total_amount) AS revenue,
        RANK() OVER (
            PARTITION BY r.city
            ORDER BY SUM(o.total_amount) DESC
        ) AS `rank`
    FROM orders AS o
    JOIN restaurants AS r
        ON r.restaurant_id = o.restaurant_id
    GROUP BY r.city, r.restaurant_name
)

SELECT
    city,
    restaurant_name,
    revenue,
    RANK() OVER(ORDER BY revenue DESC) AS city_rank
FROM ranked_restaurants
WHERE `rank` <= 1
ORDER BY city_rank;

-- Q. 7 Most Popular Dish by City:
-- Identify the most popular dish in each city based on the number of orders.

-- Q. 7 Most Popular Dish by City:
-- Identify the most popular dish in each city based on the number of orders.

WITH dish_counts AS (
    SELECT
        r.city,
        o.order_item,
        COUNT(*) AS order_count,
        RANK() OVER (
            PARTITION BY r.city
            ORDER BY COUNT(*) DESC
        ) AS `rank`
    FROM orders AS o
    JOIN restaurants AS r
        ON r.restaurant_id = o.restaurant_id
    GROUP BY r.city, o.order_item
)

SELECT
    city,
    order_item,
    order_count
FROM dish_counts
WHERE `rank` = 1
ORDER BY city;

-- Q. 8 Customer Churn:
-- Find customers who haven't placed an order in 2024 but did place an order in 2023.

SELECT DISTINCT
    o.customer_id,
    (SELECT c.customer_name
     FROM customers AS c
     WHERE o.customer_id = c.customer_id) AS name
FROM orders AS o
WHERE YEAR(o.order_date) = 2023
  AND o.customer_id NOT IN (
      SELECT customer_id
      FROM orders
      WHERE YEAR(order_date) = 2024
  );