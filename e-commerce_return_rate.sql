create database err;

use err;

select * from e_commerce_return_rate;

-- 1. How many rows and distinct customers are in the table?
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT Customer_ID) AS distinct_customers
FROM e_commerce_return_rate;

-- 2. How many orders have null or invalid key fields? (quick data-quality check)
SELECT
  SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END) AS missing_customer_id,
  SUM(CASE WHEN Purchase_Date IS NULL THEN 1 ELSE 0 END) AS missing_purchase_date,
  SUM(CASE WHEN Product_Category IS NULL THEN 1 ELSE 0 END) AS missing_category,
  SUM(CASE WHEN Total_Purchase_Amount IS NULL THEN 1 ELSE 0 END) AS missing_total_amount
FROM e_commerce_return_rate;

-- 3. Total revenue, total orders, average order value (AOV).
SELECT
  SUM(Total_Purchase_Amount) AS total_revenue,
  COUNT(*) AS total_orders,
  AVG(Total_Purchase_Amount) AS avg_order_value
FROM e_commerce_return_rate;

-- 4. Product category / returns analysis
SELECT
  Product_Category,
  COUNT(*) AS orders,
  SUM(Total_Purchase_Amount) AS revenue,
  AVG(Total_Purchase_Amount) AS avg_order_value
FROM e_commerce_return_rate
GROUP BY Product_Category
ORDER BY revenue DESC;

-- 5. Top 20 customers by revenue and their return counts.
SELECT
  Customer_ID,
  Customer_Name,
  COUNT(*) AS orders,
  SUM(Total_Purchase_Amount) AS total_spend,
  SUM(CASE WHEN Returns = 'Yes' THEN 1 ELSE 0 END) AS returns_count
FROM e_commerce_return_rate
GROUP BY Customer_ID, Customer_Name
ORDER BY total_spend DESC
LIMIT 20;

-- 6. For each customer, compute number of orders, returns, total spend, and churn status (customer-level aggregation).
SELECT
  Customer_ID,
  Customer_Name,
  COUNT(*) AS orders,
  SUM(Total_Purchase_Amount) AS total_spend,
  SUM(CASE WHEN Returns = 'Yes' THEN 1 ELSE 0 END) AS total_returns,
  MAX(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS ever_churned
FROM e_commerce_return_rate
GROUP BY Customer_ID, Customer_Name
ORDER BY total_spend DESC
LIMIT 100;

-- 7. Which payment methods have highest average order value AND high return rates (payment-linked fraud/returns suspicion)?
SELECT
  Payment_Method,
  COUNT(*) AS orders,
  AVG(Total_Purchase_Amount) AS avg_order_value,
  ROUND(100.0 * SUM(CASE WHEN Returns = 'Yes' THEN 1 ELSE 0 END)/NULLIF(COUNT(*),0),2) AS return_rate_pct
FROM e_commerce_return_rate
GROUP BY Payment_Method
ORDER BY return_rate_pct DESC, avg_order_value DESC;

-- 8. Average return probability by quantity purchased.
SELECT
  quantity,
  COUNT(*) AS orders,
  SUM(CASE WHEN Returns = 'Yes' THEN 1 ELSE 0 END) AS returned,
  ROUND(100.0 * SUM(CASE WHEN Returns = 'Yes' THEN 1 ELSE 0 END) / NULLIF(COUNT(*),0), 2) AS return_rate_pct
FROM e_commerce_return_rate
GROUP BY quantity
ORDER BY quantity;

-- 9. Return incidence by customer age group and gender.
SELECT
  CASE
    WHEN Customer_Age < 25 THEN '<25'
    WHEN Customer_Age BETWEEN 25 AND 34 THEN '25-34'
    WHEN Customer_Age BETWEEN 35 AND 44 THEN '35-44'
    WHEN Customer_Age BETWEEN 45 AND 54 THEN '45-54'
    ELSE '55+'
  END AS age_group,
  Gender,
  COUNT(*) AS orders,
  SUM(CASE WHEN Returns = 'Yes' THEN 1 ELSE 0 END) AS returns,
  ROUND(100.0 * SUM(CASE WHEN Returns = 'Yes' THEN 1 ELSE 0 END) / NULLIF(COUNT(*),0), 2) AS return_rate_pct
FROM e_commerce_return_rate
GROUP BY age_group, Gender
ORDER BY return_rate_pct DESC;

-- 10. Churn rate overall and by returns
SELECT
  SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
  COUNT(*) AS total_customers_obs,
  ROUND(100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) / NULLIF(COUNT(*),0), 2) AS churn_rate_pct
FROM e_commerce_return_rate;

