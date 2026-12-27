DROP TABLE IF EXISTS orders_clean;
CREATE TABLE orders_clean AS
WITH clean AS (
SELECT
commande_id AS order_id,
client_id,
INITCAP(TRIM(LOWER(produit))) AS product,
CASE 
	WHEN LOWER(TRIM(montant)) IN ('', 'n/a') THEN NULL
	ELSE CAST(REPLACE(REPLACE(REPLACE(REPLACE(LOWER(TRIM(montant)),
	'€', ''), ' €', ''), ' eur', ''), ',', '.') AS NUMERIC)
END AS amount,
CASE 
	WHEN TRIM(date_commande) ~ '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
	  THEN TO_TIMESTAMP(date_commande, 'DD/MM/YYYY')
	WHEN TRIM(date_commande) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
	  THEN TO_TIMESTAMP(date_commande, 'YYYY-MM-DD')
	WHEN TRIM(date_commande) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$'
	  THEN TO_TIMESTAMP(date_commande, 'YYYY-MM-DD HH24:MIN:SS')
	WHEN TRIM(date_commande) ~ '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
	  THEN TO_TIMESTAMP(date_commande, 'DD-MM-YYYY')
END AS order_date,
CASE 
	WHEN LOWER(TRIM(statut)) IN ('') THEN NULL
	WHEN LOWER(TRIM(statut)) IN ('annule', 'annulé') THEN 'Annulé'
	WHEN LOWER(TRIM(statut)) IN ('paye', 'payé') THEN 'Payé'
	ELSE INITCAP(LOWER(TRIM(statut)))
END AS status,
CASE 
	WHEN LOWER(TRIM(canal)) IN ('') THEN NULL
	ELSE INITCAP(LOWER(TRIM(canal)))
END AS sales_channel
FROM raw_orders),
anti_duplicate AS (
SELECT *, ROW_NUMBER()
OVER(PARTITION BY order_id, client_id ORDER BY order_date DESC NULLS LAST) 
AS rn 
FROM clean)
SELECT
order_id,
client_id,
product,
amount,
order_date,
status,
sales_channel
FROM anti_duplicate
WHERE rn = 1;