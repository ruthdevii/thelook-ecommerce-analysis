-- =====================================================
-- 01. CUSTOMER ANALYSIS
-- Dataset: bigquery-public-data.thelook_ecommerce
-- Goal: understand who the customers are and where they come from
-- Queries run: 9 Dec 2026
-- =====================================================


-- 1.1 Customer age profile
-- Business question: How old are our customers (youngest, oldest, average)?
-- Approach: aggregate functions over the whole users table
-- Insight: The customer base spans a wide age range, from 12 to 70 years old,
-- with an average age of 40,9. The average sits near the middle of that range,
-- but it does not show how customers are distributed across age groups.
-- The age group breakdown is shown in 1.1a.
SELECT
  MIN(age)           AS youngest_age,
  MAX(age)           AS oldest_age,
  ROUND(AVG(age), 1) AS average_age
FROM `bigquery-public-data.thelook_ecommerce.users`;


-- 1.1a Customers by age group
-- Business question: How are customers distributed across age groups?
-- Approach: CASE WHEN sorts each customer into an age group, then GROUP BY counts each group
-- Insight: The customer base spans a wide age range, from 12 to 70 years old,
-- with an average age of 40.9. The average sits near the middle of that range,
-- but it does not show how customers are distributed across age groups.
-- The age group breakdown is shown in 1.1a.
SELECT
  CASE
    WHEN age < 18 THEN 'Under 18'
    WHEN age BETWEEN 18 AND 30 THEN '18-30'
    WHEN age BETWEEN 31 AND 45 THEN '31-45'
    WHEN age BETWEEN 46 AND 60 THEN '46-60'
    ELSE '61+'
  END       AS age_group,
  COUNT(*)  AS total_users
FROM `bigquery-public-data.thelook_ecommerce.users`
GROUP BY age_group
ORDER BY MIN(age);


-- 1.2 Customers by gender
-- Business question: Is the customer base balanced between genders?
-- Approach: group users by gender and count
-- Insight: The customer base is almost evenly split by gender: 50,189 male
-- users (50.2%) versus 49,811 female users (49.8%), a gap of only 378 users.
-- Gender alone therefore does not separate customers into distinct groups.
-- A logical next step is to check whether men and women buy different products.
SELECT
  gender,
  COUNT(*) AS total_users
FROM `bigquery-public-data.thelook_ecommerce.users`
GROUP BY gender
ORDER BY total_users DESC;


-- 1.3 Top 10 countries by number of customers
-- Business question: Which countries are our biggest markets?
-- Approach: group by country, count, sort descending, keep top 10
-- Insight: Customers come from 14 countries (the data has 16 country labels
-- because Spain and Germany also appear once each under local-language names,
-- see 1.3b). The three largest markets are China (33,952 users), the United
-- States (22,397) and Brazil (14,520, labelled "Brasil"). Together they account
-- for about 70.9% of all users, so the customer base is highly concentrated in
-- three countries. A logical next step is to compare orders and revenue by
-- country, to check whether a large user base also translates into large sales.
SELECT
  country,
  COUNT(*) AS total_users
FROM `bigquery-public-data.thelook_ecommerce.users`
GROUP BY country
ORDER BY total_users DESC
LIMIT 10;


-- 1.3b Country list (supporting query)
-- Purpose: list every country label with its user count, to confirm the total
-- and to spot duplicate labels
SELECT
  country,
  COUNT(*) AS total_users
FROM `bigquery-public-data.thelook_ecommerce.users`
GROUP BY country
ORDER BY total_users DESC;


-- 1.4 Countries with a large young customer base
-- Business question: Which countries have more than 500 customers aged 18-30?
-- Approach: WHERE filters raw rows (age), HAVING filters the grouped result (count)
-- Insight: Among users aged 18-30, China has the largest group (7,469 users),
-- well ahead of the United States (4,898 users), and 9 of the 14 countries pass
-- the 500-user threshold. A logical next step is to check whether this simply
-- reflects market size (see 1.4b).
SELECT
  country,
  COUNT(*) AS young_users
FROM `bigquery-public-data.thelook_ecommerce.users`
WHERE age BETWEEN 18 AND 30
GROUP BY country
HAVING COUNT(*) > 500
ORDER BY young_users DESC;


-- 1.4a Total young users (supporting query)
-- Purpose: total size of the 18-30 group (22,073), used to calculate country shares
SELECT
  COUNT(*) AS total_young_users
FROM `bigquery-public-data.thelook_ecommerce.users`
WHERE age BETWEEN 18 AND 30;


-- 1.4b Share of young users within each country
-- Business question: Is any country's customer base noticeably younger than the others?
-- Approach: COUNTIF counts only rows that meet the condition. HAVING keeps only
-- countries with at least 1,000 users, because percentages from small groups
-- are misleading.
-- Insight: Among the 11 countries with at least 1,000 users, the share of
-- young users (18-30) ranges from 21.5% to 22.7%, so no large market has a
-- noticeably younger customer base. China accounts for 33.8% of all young users,
-- almost the same as its 34.0% share of all users, so its lead in 1.4 comes from
-- the size of its market. Countries with fewer than 1,000 users were excluded
-- because percentages from very small groups are unreliable (Austria, for
-- example, has only 1 user). The filter also drops the duplicate labels "España"
-- and "Deutschland" (see 1.3b). A logical next step is to compare the products
-- young users buy in the main countries.
SELECT
  country,
  COUNT(*)                        AS total_users,
  COUNTIF(age BETWEEN 18 AND 30)  AS young_users,
  ROUND(COUNTIF(age BETWEEN 18 AND 30) * 100 / COUNT(*), 1) AS pct_young
FROM `bigquery-public-data.thelook_ecommerce.users`
GROUP BY country
HAVING COUNT(*) >= 1000
ORDER BY total_users DESC;


-- 1.5 Customer acquisition channels
-- Business question: Where do customers come from, and does average age differ by channel?
-- Approach: group by traffic_source, count users and average their age
-- Insight: Search is the largest acquisition channel with 70,129 users (70.1%
-- of the total), followed by Organic (15.1%), Facebook (5.9%) and Email (4.9%),
-- while Display is the smallest with 3,902 users (3.9%). The customer base
-- depends heavily on a single channel, so any change in Search would strongly
-- affect user growth. Average age is almost identical across channels (40.7 to
-- 41.3), so the channel does not seem to attract a specific age group. A logical
-- next step is to compare channels by orders and revenue per user, to see which
-- channels bring the most valuable customers.
SELECT
  traffic_source,
  COUNT(*)            AS total_users,
  ROUND(AVG(age), 1)  AS average_age
FROM `bigquery-public-data.thelook_ecommerce.users`
GROUP BY traffic_source
ORDER BY total_users DESC;
