DROP TABLE IF EXISTS kpi_per_month;
CREATE TABLE kpi_per_month AS  
SELECT 
DATE_TRUNC('month', date_commande_clean):: DATE AS month,
ROUND(SUM(montant_clean), 2) AS revenue,
COUNT(*) AS nb_orders,
ROUND(AVG(montant_clean), 2) AS average_expenditure,
COUNT(DISTINCT client_id) AS nb_clients
FROM commandes_clean
WHERE statut_propre = 'Payé'
  AND date_commande_clean IS NOT NULL 
GROUP BY month 
ORDER BY revenue DESC;
