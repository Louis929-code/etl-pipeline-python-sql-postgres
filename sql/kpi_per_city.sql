DROP TABLE IF EXISTS kpi_per_city;
CREATE TABLE kpi_per_city AS
SELECT 
city,
ROUND(SUM(o.amount), 2) AS revenue,
COUNT(*) AS nb_orders,
COUNT(DISTINCT o.client_id) AS nb_clients
FROM orders_clean AS o 
JOIN clients_clean AS c ON c.client_id = o.client_id 
WHERE o.status = 'Payé'
  AND c.city IS NOT NULL 
  AND o.amount IS NOT NULL
GROUP BY city 
ORDER BY revenue DESC;