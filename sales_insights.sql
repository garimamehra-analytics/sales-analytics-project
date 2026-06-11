SELECT 'regions'     AS table_name, COUNT(*) AS rows FROM regions
UNION ALL
SELECT 'customers',                  COUNT(*)         FROM customers
UNION ALL
SELECT 'products',                   COUNT(*)         FROM products
UNION ALL
SELECT 'orders',                     COUNT(*)         FROM orders
UNION ALL
SELECT 'order_items',                COUNT(*)         FROM order_items;

TRUNCATE TABLE order_items RESTART IDENTITY CASCADE;
TRUNCATE TABLE orders RESTART IDENTITY CASCADE;
TRUNCATE TABLE products RESTART IDENTITY CASCADE;
TRUNCATE TABLE customers RESTART IDENTITY CASCADE;
TRUNCATE TABLE regions RESTART IDENTITY CASCADE;

SELECT 'regions'     AS table_name, COUNT(*) AS rows FROM regions
UNION ALL
SELECT 'customers',                  COUNT(*)         FROM customers
UNION ALL
SELECT 'products',                   COUNT(*)         FROM products
UNION ALL
SELECT 'orders',                     COUNT(*)         FROM orders
UNION ALL
SELECT 'order_items',                COUNT(*)         FROM order_items;

select * from clean_sales;

-- 1. How many total rows do we have?
SELECT COUNT(*) AS total_rows FROM order_items;

-- 2. Check for any negative sales (shouldn't happen!)
SELECT COUNT(*) AS negative_sales 
FROM order_items 
WHERE sales < 0;

-- 3. Check for negative quantity
SELECT COUNT(*) AS negative_quantity 
FROM order_items 
WHERE quantity < 0;

-- 4. Check for zero sales
SELECT COUNT(*) AS zero_sales 
FROM order_items 
WHERE sales = 0;

-- 5. Check for nulls in important columns
SELECT
    COUNT(*) FILTER (WHERE sales    IS NULL) AS null_sales,
    COUNT(*) FILTER (WHERE profit   IS NULL) AS null_profit,
    COUNT(*) FILTER (WHERE quantity IS NULL) AS null_quantity,
    COUNT(*) FILTER (WHERE discount IS NULL) AS null_discount
FROM order_items;

-- 6. Check for null customer names
SELECT COUNT(*) AS null_customer_names
FROM customers
WHERE customer_name IS NULL;

-- 7. Check for null product names
SELECT COUNT(*) AS null_product_names
FROM products
WHERE product_name IS NULL;

-- 8. Check date range -- does it make sense?
SELECT 
    MIN(order_date) AS earliest_order,
    MAX(order_date) AS latest_order
FROM orders;

-- 9. Check ship mode values -- any weird values?
SELECT ship_mode, COUNT(*) AS cnt
FROM orders
GROUP BY ship_mode
ORDER BY cnt DESC;

-- 10. Check segments
SELECT segment, COUNT(*) AS cnt
FROM customers
GROUP BY segment;

-- 11. Check categories
SELECT category, sub_category, COUNT(*) AS cnt
FROM products
GROUP BY category, sub_category
ORDER BY category;

-- 12. Check discount range -- should be between 0 and 1
SELECT 
    MIN(discount) AS min_discount,
    MAX(discount) AS max_discount
FROM order_items;

-- ================================================
-- FILE: 02_data_cleaning.sql
-- Create a clean analysis-ready table
-- ================================================

CREATE TABLE clean_sales AS
SELECT
    -- Order details
    o.order_id,
    o.order_date,
    o.ship_date,
    o.ship_mode,

    -- Customer details
    c.customer_id,
    c.customer_name,
    c.segment,

    -- Region details
    r.region_name,
    r.city,
    r.state,
    r.country,

    -- Product details
    p.product_id,
    p.product_name,
    p.category,
    p.sub_category,

    -- Sales numbers
    oi.sales,
    oi.quantity,
    oi.discount,
    oi.profit,

    -- 🆕 Derived columns (this is what shows analytical thinking!)
    ROUND(oi.profit / NULLIF(oi.sales, 0) * 100, 2)  AS profit_margin_pct,
    ROUND(oi.sales * oi.quantity, 2)                  AS total_sales_value,
    (o.ship_date - o.order_date)                      AS days_to_ship,
    EXTRACT(YEAR  FROM o.order_date)::INT             AS order_year,
    EXTRACT(MONTH FROM o.order_date)::INT             AS order_month,
    TO_CHAR(o.order_date, 'YYYY-MM')                  AS year_month,
    TO_CHAR(o.order_date, 'Q')                        AS quarter,
    CASE
        WHEN oi.discount = 0              THEN 'No Discount'
        WHEN oi.discount BETWEEN 0 AND 0.2 THEN 'Low Discount'
        WHEN oi.discount BETWEEN 0.2 AND 0.4 THEN 'Medium Discount'
        ELSE                                   'High Discount'
    END                                               AS discount_category,
    CASE
        WHEN oi.profit > 0 THEN 'Profitable'
        WHEN oi.profit = 0 THEN 'Break Even'
        ELSE                    'Loss'
    END                                               AS profit_status

FROM order_items oi
JOIN orders   o ON oi.order_id   = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
JOIN products  p ON oi.product_id  = p.product_id
JOIN regions   r ON c.region_id    = r.region_id

-- Remove any bad rows
WHERE oi.sales    > 0
  AND oi.quantity > 0;


  -- Check it looks right
SELECT COUNT(*) AS total_rows FROM clean_sales;

-- Preview first 5 rows
SELECT * FROM clean_sales LIMIT 5;

-- Check our new derived columns
SELECT 
    MIN(days_to_ship)        AS min_days,
    MAX(days_to_ship)        AS max_days,
    ROUND(AVG(days_to_ship)) AS avg_days,
    MIN(profit_margin_pct)   AS min_margin,
    MAX(profit_margin_pct)   AS max_margin,
    ROUND(AVG(profit_margin_pct), 2) AS avg_margin
FROM clean_sales;

-- Check profit status breakdown
SELECT 
    profit_status, 
    COUNT(*) AS cnt,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS pct
FROM clean_sales
GROUP BY profit_status;

-- Check discount category breakdown  
SELECT 
    discount_category,
    COUNT(*) AS cnt
FROM clean_sales
GROUP BY discount_category
ORDER BY cnt DESC;
--
SELECT 
    profit_status,
    COUNT(*)                    AS transactions,
    ROUND(SUM(sales), 2)        AS total_sales,
    ROUND(SUM(profit), 2)       AS total_profit
FROM clean_sales
GROUP BY profit_status
ORDER BY total_profit DESC;

select * from clean_sales;
SELECT COUNT(*) FROM clean_sales;
-- deleting no required columns
ALTER TABLE clean_sales 
DROP COLUMN total_sales_value;



-- INSIGHTS
--Key insights

-- what are the total sales of four years
select sum(sales) as total_sales from clean_sales;

--different countries in our dataset
select country, sum(sales) as revenue 
from clean_sales
group by country
order by revenue desc;

--different states in our dataset
select state, sum(sales) as revenue 
from clean_sales
group by state
order by revenue desc;

--different cities in our dataset
select state,city, sum(sales) as revenue 
from clean_sales
group by state,city
order by revenue desc;

--different shipping modes available for the customers
select ship_mode
from clean_sales
group by ship_mode; 

-- Which ship mode is most profitable?
SELECT
    ship_mode,
    COUNT(DISTINCT order_id)         AS total_orders,
    ROUND(SUM(sales), 2)             AS total_revenue,
    ROUND(SUM(profit), 2)            AS total_profit,
    ROUND(AVG(profit_margin_pct), 2) AS avg_margin_pct
FROM clean_sales
GROUP BY ship_mode
ORDER BY total_profit DESC;

--different categories and which is making highest revenue
select category,sum(sales) as revenue
from clean_sales
group by category
order by revenue desc;

--exploring different subcategories under different categories
select category,sub_category
from clean_sales
group by category,sub_category
order by category;

-- Total quantity per category and sub_category
SELECT 
    category,
    sub_category,
    SUM(quantity)  AS total_quantity,
    COUNT(*)       AS total_transactions
FROM clean_sales
GROUP BY category, sub_category
ORDER BY total_quantity DESC;

-- What percentage of transactions fall in each discount category?
SELECT
    discount_category,
    COUNT(*)                                    AS total_transactions,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) 
        OVER(), 2)                              AS transaction_pct,
    ROUND(SUM(sales), 2)                        AS total_sales,
    ROUND(SUM(profit), 2)                       AS total_profit,
    COUNT(*) FILTER 
        (WHERE profit_status = 'Loss')          AS loss_count,
    ROUND(COUNT(*) FILTER 
        (WHERE profit_status = 'Loss') * 100.0 
        / COUNT(*), 2)                          AS loss_pct
FROM clean_sales
GROUP BY discount_category
ORDER BY loss_pct DESC; 


-- How is our revenue growing month by month?
SELECT
    year_month,
    ROUND(SUM(sales), 2)                                    AS total_revenue,
    ROUND(SUM(profit), 2)                                   AS total_profit,
    COUNT(DISTINCT order_id)                                AS total_orders,
    ROUND(SUM(sales) - LAG(SUM(sales)) 
        OVER (ORDER BY year_month), 2)                      AS revenue_change,
    ROUND((SUM(sales) - LAG(SUM(sales)) 
        OVER (ORDER BY year_month)) / 
        NULLIF(LAG(SUM(sales)) 
        OVER (ORDER BY year_month), 0) * 100, 2)           AS mom_growth_pct
FROM clean_sales
GROUP BY year_month
ORDER BY year_month;

--Which month generates the most revenue
SELECT
    year_month,
    ROUND(SUM(sales), 2)  AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    COUNT(DISTINCT order_id) AS total_orders
FROM clean_sales
GROUP BY year_month
ORDER BY total_revenue DESC  -- 👈 this puts highest revenue on top
LIMIT 5;  -- 👈 shows only top 5 months

--Which city has most customers?
-- Customers per city
SELECT 
    r.city,
    r.state,
    r.region_name,
    COUNT(DISTINCT c.customer_id) AS total_customers
FROM regions r
JOIN customers c ON r.region_id = c.region_id
GROUP BY r.city, r.state, r.region_name
ORDER BY total_customers DESC
LIMIT 10;
-- Who are our most valuable customers?
SELECT
    customer_name,
    segment,
    city,
    COUNT(DISTINCT order_id)         AS total_orders,
    ROUND(SUM(sales), 2)             AS total_revenue,
    ROUND(SUM(profit), 2)            AS total_profit,
    ROUND(AVG(profit_margin_pct), 2) AS avg_margin_pct,
    RANK() OVER (ORDER BY SUM(sales) DESC) AS revenue_rank
FROM clean_sales
GROUP BY customer_name, segment, city
ORDER BY total_revenue DESC
LIMIT 10;

 -- Deep dive into our top customer Sean Miller
SELECT
    customer_name,
    segment,
    city,
    region_name,
    category,
    COUNT(DISTINCT order_id)         AS total_orders,
    ROUND(SUM(sales), 2)             AS total_revenue,
    ROUND(SUM(profit), 2)            AS total_profit,
    ROUND(AVG(profit_margin_pct), 2) AS avg_margin_pct,
    profit_status
FROM clean_sales
WHERE customer_name = 'Sean Miller'
GROUP BY customer_name, segment, city, 
         region_name, category, profit_status
ORDER BY total_revenue DESC;

--Which region sells which category the most?
-- Region vs category breakdown
SELECT
    r.region_name,
    p.category,
    COUNT(DISTINCT o.order_id)  AS total_orders,
    ROUND(SUM(oi.sales), 2)     AS total_sales,
    ROUND(SUM(oi.profit), 2)    AS total_profit
FROM regions r
JOIN customers   c  ON r.region_id   = c.region_id
JOIN orders      o  ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products    p  ON oi.product_id = p.product_id
GROUP BY r.region_name, p.category
ORDER BY r.region_name, total_sales DESC;

-- Query 3: Which region is performing best?
SELECT
    region_name,
    COUNT(DISTINCT order_id)         AS total_orders,
    COUNT(DISTINCT customer_id)      AS total_customers,
    ROUND(SUM(sales), 2)             AS total_revenue,
    ROUND(SUM(profit), 2)            AS total_profit,
    ROUND(AVG(profit_margin_pct), 2) AS avg_margin_pct,
    RANK() OVER (ORDER BY SUM(profit) DESC) AS profit_rank
FROM clean_sales
GROUP BY region_name
ORDER BY total_profit DESC;

-- Which cities in West region are most profitable?
SELECT
    region_name,
    state,
    city,
    COUNT(DISTINCT order_id)    AS total_orders,
    ROUND(SUM(sales), 2)        AS total_revenue,
    ROUND(SUM(profit), 2)       AS total_profit,
    ROUND(AVG(profit_margin_pct), 2) AS avg_margin_pct
FROM clean_sales
WHERE region_name = 'West'
GROUP BY region_name, state, city
ORDER BY total_profit DESC
LIMIT 10;


-- Which category and sub-category makes most profit?
SELECT
    category,
    sub_category,
    COUNT(DISTINCT order_id)         AS total_orders,
    ROUND(SUM(sales), 2)             AS total_revenue,
    ROUND(SUM(profit), 2)            AS total_profit,
    ROUND(AVG(profit_margin_pct), 2) AS avg_margin_pct,
    RANK() OVER (ORDER BY SUM(profit) DESC) AS profit_rank
FROM clean_sales
GROUP BY category, sub_category
ORDER BY total_profit DESC;

-- Are furniture products getting more discounts? why they are going in the loss.
SELECT
    category,
    ROUND(AVG(discount) * 100, 2)    AS avg_discount_pct,
    ROUND(AVG(profit_margin_pct), 2) AS avg_profit_margin,
    COUNT(*) FILTER 
        (WHERE profit_status = 'Loss') AS loss_transactions,
    COUNT(*)                          AS total_transactions
FROM clean_sales
GROUP BY category
ORDER BY avg_discount_pct DESC;
--Year wise revenue
SELECT
    order_year,
    ROUND(SUM(sales), 2) AS yearly_revenue
FROM clean_sales
GROUP BY order_year
ORDER BY order_year;

-- Total revenue across ALL years
SELECT ROUND(SUM(sales), 2) AS total_revenue_all_time
FROM clean_sales;

-- Which customer segment brings most value?
SELECT
    segment,
    COUNT(DISTINCT customer_id)       AS total_customers,
    COUNT(DISTINCT order_id)          AS total_orders,
    ROUND(SUM(sales), 2)              AS total_revenue,
    ROUND(SUM(profit), 2)             AS total_profit,
    ROUND(AVG(sales), 2)              AS avg_order_value,
    ROUND(SUM(profit) / 
        NULLIF(SUM(sales),0) * 100,2) AS profit_margin_pct
FROM clean_sales
GROUP BY segment
ORDER BY total_revenue DESC;

-- Which region has highest average order value?
SELECT
    r.region_name,
    COUNT(DISTINCT c.customer_id)        AS total_customers,
    COUNT(DISTINCT o.order_id)           AS total_orders,
    ROUND(SUM(oi.sales), 2)              AS total_revenue,
    ROUND(SUM(oi.sales) / 
        NULLIF(COUNT(DISTINCT 
        c.customer_id), 0), 2)           AS avg_revenue_per_customer,
    ROUND(SUM(oi.sales) / 
        NULLIF(COUNT(DISTINCT 
        o.order_id), 0), 2)              AS avg_order_value
FROM regions r
JOIN customers   c  ON r.region_id   = c.region_id
JOIN orders      o  ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
GROUP BY r.region_name
ORDER BY avg_revenue_per_customer DESC;

-- Are discounts killing our profit?
SELECT
    discount_category,
    COUNT(*)                          AS transactions,
    ROUND(AVG(discount) * 100, 2)    AS avg_discount_pct,
    ROUND(SUM(sales), 2)             AS total_sales,
    ROUND(SUM(profit), 2)            AS total_profit,
    ROUND(AVG(profit_margin_pct), 2) AS avg_margin_pct,
    COUNT(*) FILTER 
        (WHERE profit_status = 'Loss') AS loss_transactions
FROM clean_sales
GROUP BY discount_category
ORDER BY avg_discount_pct;


--How has the business grown year over year?
WITH yearly AS (
    SELECT
        order_year,
        ROUND(SUM(sales), 2)        AS total_revenue,
        ROUND(SUM(profit), 2)       AS total_profit,
        COUNT(DISTINCT order_id)    AS total_orders,
        COUNT(DISTINCT customer_id) AS total_customers
    FROM clean_sales
    GROUP BY order_year
)
SELECT
    order_year,
    total_revenue,
    total_profit,
    total_orders,
    total_customers,
    ROUND(total_revenue - LAG(total_revenue) 
        OVER (ORDER BY order_year), 2)            AS revenue_growth,
    ROUND((total_revenue - LAG(total_revenue) 
        OVER (ORDER BY order_year)) / 
        NULLIF(LAG(total_revenue) 
        OVER (ORDER BY order_year), 0) * 100, 2) AS yoy_growth_pct
FROM yearly
ORDER BY order_year;

--Which ship mode is most used and is it profitable?
-- Ship mode performance analysis
SELECT
    ship_mode,
    COUNT(DISTINCT order_id)          AS total_orders,
    ROUND(AVG(days_to_ship), 2)       AS avg_days_to_ship,
    ROUND(SUM(sales), 2)              AS total_revenue,
    ROUND(SUM(profit), 2)             AS total_profit,
    ROUND(AVG(profit_margin_pct), 2)  AS avg_margin_pct,
    ROUND(COUNT(*) * 100.0 / 
        SUM(COUNT(*)) OVER(), 2)      AS usage_pct
FROM clean_sales
GROUP BY ship_mode
ORDER BY total_profit DESC;

--Are we retaining customers or always finding new ones?
-- Repeat vs new customers per year
WITH customer_orders AS (
    SELECT
        customer_id,
        customer_name,
        order_year,
        COUNT(DISTINCT order_id) AS yearly_orders
    FROM clean_sales
    GROUP BY customer_id, customer_name, order_year
),
customer_type AS (
    SELECT
        customer_id,
        customer_name,
        order_year,
        CASE
            WHEN LAG(order_year) OVER 
                (PARTITION BY customer_id 
                ORDER BY order_year) IS NULL 
            THEN 'New Customer'
            ELSE 'Repeat Customer'
        END AS customer_type
    FROM customer_orders
)
SELECT
    order_year,
    customer_type,
    COUNT(DISTINCT customer_id) AS total_customers
FROM customer_type
GROUP BY order_year, customer_type
ORDER BY order_year, customer_type;

--Which exact products are bleeding money?
-- Top 10 loss making products
SELECT
    product_name,
    category,
    sub_category,
    COUNT(DISTINCT order_id)          AS total_orders,
    ROUND(SUM(sales), 2)              AS total_revenue,
    ROUND(SUM(profit), 2)             AS total_profit,
    ROUND(AVG(discount) * 100, 2)     AS avg_discount_pct,
    ROUND(AVG(profit_margin_pct), 2)  AS avg_margin_pct
FROM clean_sales
GROUP BY product_name, category, sub_category
HAVING SUM(profit) < 0
ORDER BY total_profit ASC
LIMIT 5;

-- Customers who bought in 2016 but NOT in 2017
SELECT
    customer_name,
    segment,
    region_name,
    ROUND(SUM(sales), 2)   AS lifetime_revenue,
    ROUND(SUM(profit), 2)  AS lifetime_profit,
    MAX(order_date)        AS last_purchase_date
FROM clean_sales
WHERE customer_id NOT IN (
    SELECT DISTINCT customer_id
    FROM clean_sales
    WHERE order_year = 2017
)
AND order_year = 2016
GROUP BY customer_name, segment, region_name
ORDER BY lifetime_revenue DESC;