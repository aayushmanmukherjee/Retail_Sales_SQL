-- Create Table
DROP TABLE IF EXISTS sales;
CREATE TABLE sales (
	transactions_id	INT PRIMARY KEY,
	sale_date DATE,
	sale_time TIME,	
	customer_id	INT,
	gender VARCHAR(15),
	age	INT,
	category VARCHAR(15),	
	quantiy	INT,
	price_per_unit FLOAT,	
	cogs FLOAT,
	total_sale FLOAT
);

-- Data Exploration and Cleaning

-- Determine the total number of records in the dataset
SELECT COUNT(transactions_id) AS total_records FROM sales;

-- Find out how many unique customers are in the dataset
SELECT COUNT(DISTINCT(customer_id)) AS total_unique_customers FROM sales;

-- Identify all unique product categories in the dataset
SELECT DISTINCT(category) FROM sales;

-- Checking for any null values in the dataset
SELECT * FROM sales
WHERE price_per_unit IS NULL OR cogs IS NULL OR total_sale IS NULL;
-- Delete records with missing data
DELETE FROM sales
WHERE price_per_unit IS NULL OR cogs IS NULL OR total_sale IS NULL;

-- Business problems and answers (Data Analysis)

-- Q1. Retrieve all columns for sales made on '2022-11-05'
SELECT * FROM sales
WHERE sale_date = '2022-11-05';

-- Q2. Retrieve all transactions where the category is 'Clothing' and the quantity sold is more than or equal to 4 in the month of Nov-2022
SELECT * FROM sales
WHERE category = 'Clothing' AND quantiy >= 4 
AND sale_date BETWEEN '2022-11-01' AND '2022-12-01';

-- Q3. Calculate the total sales (total_sale) for each category
SELECT category, COUNT(*) AS total_orders, SUM(total_sale) AS total_sales 
FROM sales
GROUP BY category;

-- Q4. Find the average age of customers who purchased items from the 'Beauty' category
SELECT ROUND(AVG(age),2) AS avg_age_customers_beauty_category 
FROM sales
WHERE category = 'Beauty';

-- Q5. Find all transactions where the total_sale is greater than 1000
SELECT * FROM sales
WHERE total_sale > 1000;

-- Q6. Find the total number of transactions made by each gender in each category.
SELECT gender, category, COUNT(transactions_id) AS total_transactions
FROM sales
GROUP BY gender, category;

-- Q7. (i)Calculate the average sale for each month
CREATE VIEW sales_monthly AS
SELECT EXTRACT(YEAR FROM sale_date) AS year,
	   EXTRACT(MONTH FROM sale_date) AS month,
	   ROUND(AVG(total_sale)::numeric, 2) AS avg_sale_monthly
FROM sales
GROUP BY year, month
ORDER BY year, month ASC;
SELECT * FROM sales_monthly;

-- (ii) Find out best selling month in each year
SELECT year, month, avg_sale_monthly
FROM (SELECT *,
      RANK() OVER (PARTITION BY year ORDER BY avg_sale_monthly DESC) AS r
      FROM sales_monthly) t
WHERE r = 1;

-- Q8. Find the top 5 customers based on the highest total sales
SELECT customer_id, SUM(total_sale) AS total_sale FROM sales
GROUP BY customer_id
ORDER BY total_sale DESC
LIMIT 5

-- Q9. Find the number of unique customers who purchased items from each category
SELECT category, COUNT(DISTINCT(customer_id)) AS no_of_customers
FROM sales
GROUP BY category;

-- Q10. Create each shift and number of orders (Morning <12, Afternoon Between 12 & 17, Evening >17)
WITH hourly_sale AS (
SELECT transactions_id,
	CASE
		WHEN EXTRACT(HOUR FROM sale_time) < 12 THEN 'Morning'
		WHEN EXTRACT(HOUR FROM sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
		ELSE 'Evening'
	END AS shifts
FROM sales
)
SELECT shifts, COUNT(transactions_id) AS no_of_orders
FROM hourly_sale
GROUP BY shifts;
