DROP TABLE IF EXISTS kpi_per_product;
CREATE TABLE kpi_per_product AS
SELECT 
product,
ROUND(SUM(amount), 2) AS revenue,
COUNT(*) AS nb_sales,
ROUND(AVG(amount), 2) AS avg_basket_value
FROM orders_clean 
WHERE amount IS NOT NULL
GROUP BY product 
ORDER BY revenue DESC;