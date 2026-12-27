DROP TABLE IF EXISTS kpi_per_month;
CREATE TABLE kpi_per_month AS  
SELECT 
DATE_TRUNC('month', order_date):: DATE AS month,
ROUND(SUM(amount), 2) AS revenue,
COUNT(*) AS order_count,
ROUND(AVG(amount), 2) AS avg_basket_value,
COUNT(DISTINCT client_id) AS customer_count
FROM orders_clean
WHERE status = 'Payé'
  AND order_date IS NOT NULL 
GROUP BY month 
ORDER BY revenue DESC;
