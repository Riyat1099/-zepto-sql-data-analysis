USE zepto_sql_project;

drop table if exists zepto;

create table zepto(
sku_id serial primary key,
category varchar (120),
name VARCHAR(150) NOT NULL,
MRP Numeric (8,2),
discount_percent numeric (5,2),
available_quantity INT,
Discounted_Selling_Price numeric (8,2),
Weight_In_Grms INT,
Out_of_stock Boolean,
quantity INT
);


--- data exploration
-- Count Rows
Select count(*) from zepto_v2;

--- sample data
select * from zepto_v2
limit 10;

-- adding SKU_id column
ALTER TABLE zepto_v2
ADD COLUMN sku_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY FIRST;

DESCRIBE zepto_v2;

-- null values
SELECT * FROM zepto_v2
WHERE
    name IS NULL 
    OR 
    category IS NULL
	OR 
    MRP IS NULL
	OR 
    discount_percent IS NULL
    OR 
    Discounted_Selling_Price IS NULL
	OR 
    Weight_In_Gms IS NULL
	OR 
    available_quantity IS NULL
    or
	Out_of_stock IS NULL
    OR 
   quantity IS NULL
	OR 
    Weight_In_Gms IS NULL;
    

-- different product category

select distinct category
from zepto_v2
order by category;
 
-- product in stock vs out of stock 
select out_of_stock, count(sku_id)
from zepto_v2
group by Out_of_stock;

-- product names present multiple times

select name, count(sku_id) as "Number of SKUs"
from zepto_v2
group by name
having count(sku_id) > 1
order by count(sku_id) desc;


-- data cleaning
-- product where price = 0
select * from zepto_v2
where MRP = 0 or Discounted_Selling_Price = 0;

SELECT *
FROM zepto_v2
WHERE MRP = 0;

DELETE FROM zepto_v2
WHERE MRP = 0
AND sku_id > 0;

-- convert paise to rupees
SELECT sku_id, name, MRP, Discounted_Selling_Price
FROM zepto_v2;


-- Q1. Find the top 10 best-value products based on the discount percentage.

select distinct name, mrp, discount_percent
from zepto_v2
order by discount_percent desc
limit 10;

-- Q2. What are the products with high MRP but out of stock?

select distinct name,MRP
from zepto_v2
where out_of_stock = 1 and mrp>300
order by mrp desc;

-- Q3. Calculate estimated revenue for each category.

select category,
sum(discounted_selling_price*available_quantity) as total_revenue
from zepto_v2
group by category
order by total_revenue desc
limit 5;

-- Q4. Find all products where MRP is greater than ₹500 and discount is less than 10%.
select distinct name, mrp, discount_percent
from zepto_v2
where mrp > 500 and discount_percent < 10
order by mrp desc,
discount_percent desc;

-- Q5. Identify the top 5 categories offering the highest average discount percentage.

select category,
round(avg(discount_percent),2) as avg_discount
from zepto_v2
group by category
order by avg_discount desc
limit 5;

-- Q6. Find the price per gram for products above 100g and sort by best value.

SELECT DISTINCT
    name,
    weight_in_gms,
    discounted_selling_price,
    ROUND(discounted_selling_price / weight_in_gms, 2) AS price_per_gram
FROM zepto_v2
WHERE weight_in_gms >= 100
ORDER BY price_per_gram ASC;

 -- Q7. Group the products into categories like Low, Medium, Bulk.
 
select distinct name, weight_in_gms,
case when weight_in_gms < 1000 then 'Low'
     when weight_in_gms < 5000 then 'Medium'
     else 'bulk'
     end as weight_category
from zepto_v2;

-- Q8. What is the total inventory weight per category?
select category, sum(weight_in_gms * available_quantity) as total_weight
from zepto_v2
group by category
order by total_weight;







