# Retail Sales Analysis (SQL)

## Overview
This project analyzes retail transaction data using PostgreSQL to uncover actionable business insights related to revenue performance, customer demographics, and product category trends.

## Objectives

- Analyze daily and monthly sales trends
- Evaluate category-wise revenue performance
- Identify high-value transactions
- Understand customer behavior by age and gender
- Detect bulk purchasing patterns

## Tools Used

- PostgreSQL

### 1. Database Setup

- **Database Creation**: The project starts by creating a database named `retail_sales`.
- **Table Creation**: A table named `sales` is created to store the sales data. The table structure includes columns for transaction ID, sale date, sale time, customer ID, gender, age, product category, quantity sold, price per unit, cost of goods sold (COGS), and total sale amount.

```sql
CREATE DATABASE retail_sales;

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
```

### 2. Data Exploration & Cleaning

- **Record Count**: Determine the total number of records in the dataset.

```sql
SELECT COUNT(transactions_id) AS total_records FROM sales;
```
- **Customer Count**: Find out how many unique customers are in the dataset.

```sql
SELECT COUNT(DISTINCT(customer_id)) AS total_unique_customers FROM sales;
```
- **Category Count**: Identify all unique product categories in the dataset.

```sql
SELECT DISTINCT(category) FROM sales;
```
- **Null Value Check**: Check for any null values in the dataset and delete records with missing values

```sql
SELECT * FROM sales
WHERE price_per_unit IS NULL OR cogs IS NULL OR total_sale IS NULL;
```

```sql
DELETE FROM sales
WHERE price_per_unit IS NULL OR cogs IS NULL OR total_sale IS NULL;
```


### 3. Data Analysis & Findings

The following SQL queries were developed to answer specific business questions:

1. **Retrieve all columns for sales made on '2022-11-05**:
```sql
SELECT * FROM sales
WHERE sale_date = '2022-11-05';
```

Observations:

- Total 11 transactions were recorded on 5th Nov 2022.
- Majority purchases were from Beauty and Clothing categories.
- Sales were spread throughout the day, with higher activity in the evening.
- Both male and female customers contributed almost equally.

2. **Retrieve all transactions where the category is 'Clothing' and the quantity sold is more than or equal to 4 in the month of Nov-2022**:
```sql
SELECT * FROM sales
WHERE category = 'Clothing' AND quantiy >= 4 
AND sale_date BETWEEN '2022-11-01' AND '2022-12-01';
```
Observations:

- High-quantity Clothing purchases (4 units) were frequent in November 2022.
- Customers across different age groups bought in bulk.
- Both male and female customers contributed to bulk purchases.
- Clothing category shows strong demand during November.


3. **Calculate the total sales (total_sale) for each category.**:
```sql
SELECT category, COUNT(*) AS total_orders, SUM(total_sale) AS total_sales 
FROM sales
GROUP BY category;
```

Observations:

- Electronics generated the highest revenue (313,810).
- Clothing had the highest number of orders (701 transactions).
- Beauty category generated the lowest total revenue among the three.
- Overall sales distribution is relatively balanced across categories.

4. **Find the average age of customers who purchased items from the 'Beauty' category.**:
```sql
SELECT ROUND(AVG(age),2) AS avg_age_customers_beauty_category 
FROM sales
WHERE category = 'Beauty';
```

Observations:

- The average customer purchasing Beauty products is around 40 years old.
- Beauty products are mainly purchased by middle-aged customers.

5. **Find all transactions where the total_sale is greater than 1000**:
```sql
SELECT * FROM sales
WHERE total_sale > 1000;
```

Observations:

- A significant number of transactions had sales greater than 1000.
- Electronics and Clothing frequently appear in high-value sales.
- Both genders contribute, but female customers appear slightly more frequently in high-value purchases.

6. **Find the total number of transactions made by each gender in each category.**:
```sql
SELECT gender, category, COUNT(transactions_id) AS total_transactions
FROM sales
GROUP BY gender, category;
```

Observations:

- Sales contribution from male and female customers is relatively balanced.
- Female customers contribute slightly more to high-value transactions.
- No heavy dependency on a single gender segment.


7.(i) **Calculate the average sale for each month**:
```sql
CREATE VIEW sales_monthly AS
SELECT EXTRACT(YEAR FROM sale_date) AS year,
	   EXTRACT(MONTH FROM sale_date) AS month,
	   ROUND(AVG(total_sale)::numeric, 2) AS avg_sale_monthly
FROM sales
GROUP BY year, month
ORDER BY year, month ASC;
```

```sql
SELECT * FROM sales_monthly;
```
(ii) **Find out best selling month in each year**:

```sql
SELECT year, month, avg_sale_monthly
FROM (SELECT *,
      RANK() OVER (PARTITION BY year ORDER BY avg_sale_monthly DESC) AS r
      FROM sales_monthly) t
WHERE r = 1;
```
Observations:

- Sales show variation across months, indicating seasonal demand.
- Certain months (like November and December) show higher revenue.
- Sales growth is influenced by bulk purchases and high-priced items.

8. **Find the top 5 customers based on the highest total sales **:
```sql
SELECT customer_id, SUM(total_sale) AS total_sale FROM sales
GROUP BY customer_id
ORDER BY total_sale DESC
LIMIT 5
```

9. **Find the number of unique customers who purchased items from each category.**:
```sql
SELECT category, COUNT(DISTINCT(customer_id)) AS no_of_customers
FROM sales
GROUP BY category;
```

Observations:

- Almost equal number of unique customers from each category.
- Beauty (141), Clothing (149) and Electronics (144).

10. **Create each shift and number of orders (Assuming Morning <12, Afternoon Between 12 & 17, Evening >17)**:
```sql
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
```

Observations:

- Maximum in evening (1062 orders), followed by morning (558 orders) and then afternoon (377 orders).

## Findings

- This retail sales analysis provides insights into customer purchasing behavior, category performance, and high-value transactions.
- The analysis shows that Electronics generated the highest overall revenue, while Clothing recorded the highest number of transactions, indicating strong and consistent demand. Beauty products, although slightly lower in revenue, attract middle-aged customers with an average age of approximately 40 years.
- Bulk purchases significantly impact revenue, especially in Clothing and Electronics categories. Transactions exceeding 1000 in total sale are primarily driven by higher unit prices and larger quantities purchased. Sales activity appears consistent across genders, with balanced contributions from male and female customers.
- November shows strong demand in the Clothing category, particularly in bulk purchases, indicating possible seasonal or promotional influence.
- Overall, the dataset reflects stable category performance, consistent high-value sales, and a diverse customer age group contributing to revenue.

## Conclusion

The retail business demonstrates balanced category performance with Electronics leading in revenue and Clothing leading in order volume. High-value transactions are driven by bulk purchases and premium pricing. Middle-aged customers form a strong segment for Beauty products. Strategic focus on bulk sales and high-demand months like November can further improve profitability.

- [Dataset link](https://github.com/aayushmanmukherjee/Retail_Sales_SQL/blob/main/SQL%20%20Retail%20Sales%20Analysis_utf%20.csv)
- [SQL queries file link](https://github.com/aayushmanmukherjee/Retail_Sales_SQL/blob/main/retail_sales_queries.sql)
