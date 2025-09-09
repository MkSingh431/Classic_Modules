-- classic Modules
select *from customers;
select *from employees;
select *from offices;
select *from `order details`;
select *from payments;
select *from orders;
select *from productlines;
select *from products;

-- What is the total revenue per year?
SELECT 
    YEAR(o.orderDate) AS year,
    SUM(od.quantityOrdered * od.priceEach) AS total_revenue
FROM orders o
JOIN `order details` od 
    ON o.orderNumber = od.orderNumber
GROUP BY YEAR(o.orderDate)
ORDER BY year;

-- What is the total revenue per product line?
SELECT 
    p.productLine,
    ROUND(SUM(od.quantityOrdered * od.priceEach),
            2) AS total_revenue
FROM
    `order details` od
        JOIN
    products p ON p.productCode = od.productCode
GROUP BY p.productline;

-- Who are the top 10 customers by revenue?
SELECT 
    c.customerName,
    ROUND(SUM(od.quantityordered * od.priceEach),
            2) AS total_revenue
FROM
    customers c
        JOIN
    orders o ON c.customerNumber = o.customerNumber
        JOIN
    `order details` od ON od.orderNumber = o.orderNumber
GROUP BY c.customerName
ORDER BY total_revenue DESC
LIMIT 10;


-- Which products have the highest total sales?
SELECT 
    p.productName,
    ROUND(SUM(od.quantityordered * od.priceEach),
            2) AS total_Sales
FROM
    products p
        JOIN
    `order details` od ON od.productcode = p.productcode
GROUP BY p.productName
ORDER BY total_sales DESC
LIMIT 10;

-- What is the average order value?
WITH order_totals AS (
    SELECT 
        o.orderNumber,
        SUM(od.quantityOrdered * od.priceEach) AS order_revenue
    FROM orders o
    JOIN `order details` od 
        ON o.orderNumber = od.orderNumber
    GROUP BY o.orderNumber
)
SELECT 
    ROUND(AVG(order_revenue), 2) AS avg_order_value
FROM order_totals;


-- Which month has the highest number of orders?
SELECT 
    YEAR(orderDate) AS year,
    MONTH(orderDate) AS month,
    COUNT(orderNumber) AS total_orders
FROM orders
GROUP BY YEAR(orderDate), MONTH(orderDate)
ORDER BY total_orders DESC
LIMIT 1;


-- What percentage of orders are cancelled?
SELECT 
    ROUND(
        100.0 * SUM(CASE WHEN status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 
        2
    ) AS cancelled_order_percentage
FROM orders;


-- What is the average number of items per order?
WITH order_item_counts AS (
    SELECT 
        orderNumber,
        SUM(quantityOrdered) AS total_items
    FROM `order details`
    GROUP BY orderNumber
)
SELECT 
    ROUND(AVG(total_items), 2) AS avg_items_per_order
FROM order_item_counts;

-- Which country places the most orders?
SELECT 
    c.country,
    ROUND(SUM(od.quantityordered * priceEach), 2) AS total_orders
FROM
    customers c
        JOIN
    orders o ON o.customerNumber = c.customerNumber
        JOIN
    `order details` od ON od.orderNumber = o.orderNumber
GROUP BY c.country
ORDER BY total_orders DESC;

-- What is the average payment amount per customer?
with total_customers as (
select customerNumber, sum(amount) as total_amount
from payments
group by customerNumber
)
select round(avg(total_amount),2) as per_customer_avg
from total_customers;


-- How many employees work in each office?
SELECT 
    e.officeCode,
    o.city,
    COUNT(e.employeeNumber) AS total_employees
FROM employees e
JOIN offices o 
    ON e.officeCode = o.officeCode
GROUP BY e.officeCode, o.city
ORDER BY total_employees DESC;


-- Which office generates the most revenue?
SELECT 
    e.officeCode,
    o.city,
    SUM(p.amount) AS total_revenue
FROM payments p
JOIN customers c 
    ON p.customerNumber = c.customerNumber
JOIN employees e 
    ON c.salesRepEmployeeNumber = e.employeeNumber
JOIN offices o 
    ON e.officeCode = o.officeCode
GROUP BY e.officeCode, o.city
ORDER BY total_revenue DESC
LIMIT 1;


-- Which sales representative (employee) has the highest sales?
SELECT 
    c.salesRepEmployeeNumber,
    o.officeCode,
    o.city,
    CONCAT(e.firstName, ' ', e.lastName) AS EmpName,
    SUM(p.amount) AS total_amount
FROM employees e
JOIN offices o 
    ON e.officeCode = o.officeCode
JOIN customers c 
    ON c.salesRepEmployeeNumber = e.employeeNumber
JOIN payments p 
    ON p.customerNumber = c.customerNumber
GROUP BY c.salesRepEmployeeNumber, o.officeCode, o.city, EmpName
ORDER BY total_amount DESC
limit 5;

-- What is the profit margin per product line?
SELECT 
    pl.productLine,
    round(sum(od.quantityOrdered * od.priceEach),2) AS total_revenue,
   round(SUM(od.quantityOrdered * p.buyPrice),2) AS total_cost,
   round(SUM(od.quantityOrdered * (od.priceEach - p.buyPrice)),2) AS total_profit,
    ROUND((SUM(od.quantityOrdered * (od.priceEach - p.buyPrice)) 
          / SUM(od.quantityOrdered * od.priceEach)) * 100, 2) AS profit_margin_percent
FROM `order details` od
JOIN products p 
    ON od.productCode = p.productCode
JOIN productlines pl 
    ON p.productLine = pl.productLine
GROUP BY pl.productLine
ORDER BY profit_margin_percent DESC;



-- What are the top 5 countries by revenue?
select c.country, round(sum(p.amount),2) as total_revenue
from customers c
join payments p on c.customernumber = p.customerNumber
group by c.country
limit 5;


-- Which customers have not placed any orders?
SELECT 
    c.customerNumber,
    c.customerName,
    c.contactFirstName,
    c.contactLastName,
    c.country
FROM customers c
LEFT JOIN orders o 
    ON c.customerNumber = o.customerNumber
WHERE o.orderNumber IS NULL
ORDER BY c.customerName;



-- How many new customers were added each year?
WITH first_order AS (
    SELECT 
        c.customerNumber,
        MIN(o.orderDate) AS first_order_date
    FROM customers c
    JOIN orders o 
        ON c.customerNumber = o.customerNumber
    GROUP BY c.customerNumber
)
SELECT 
    YEAR(first_order_date) AS year,
    COUNT(customerNumber) AS new_customers
FROM first_order
GROUP BY YEAR(first_order_date)
ORDER BY year;



-- What is the trend of revenue growth over time?
WITH yearly_revenue AS (
    SELECT 
        YEAR(o.orderDate) AS year,
       round(SUM(od.quantityOrdered * od.priceEach),2) AS total_revenue
    FROM orders o
    JOIN `order details` od 
        ON o.orderNumber = od.orderNumber
    GROUP BY YEAR(o.orderDate)
)
SELECT 
    year,
    total_revenue,
    ROUND(
        (total_revenue - LAG(total_revenue) OVER (ORDER BY year)) 
        / LAG(total_revenue) OVER (ORDER BY year) * 100, 2
    ) AS revenue_growth_percent
FROM yearly_revenue
ORDER BY year;





