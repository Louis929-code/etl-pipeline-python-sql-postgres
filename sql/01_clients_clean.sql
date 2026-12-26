DROP TABLE IF EXISTS clients_clean;
CREATE TABLE clients_clean AS
WITH clean AS (
SELECT
client_id,
INITCAP(TRIM(LOWER(nom_complet))) AS full_name,
LOWER(TRIM(email)) AS email,
CASE 
	WHEN TRIM(ville) = '' THEN NULL
	ELSE INITCAP(LOWER(TRIM(ville)))
END AS city,
CASE 
	WHEN TRIM(date_inscription) ~ '^[0-9]{4}/[0-9]{2}/[0-9]{2}$'
	  THEN TO_DATE(date_inscription, 'YYYY/MM/DD')
	WHEN TRIM(date_inscription) ~ '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
	  THEN TO_DATE(date_inscription, 'DD/MM/YYYY')
	WHEN TRIM(date_inscription) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
	  THEN TO_DATE(date_inscription, 'YYYY-MM-DD')
	WHEN TRIM(date_inscription) ~ '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
	  THEN TO_DATE(date_inscription, 'DD-MM-YYYY')
END AS registration_date,
CASE 
	WHEN LOWER(TRIM(age)) IN ('', 'n/a', 'null') THEN NULL
	ELSE CAST(CAST(REPLACE(REPLACE(REPLACE(LOWER(TRIM(age)), 'ans', ''), ' ans', ''), ',', '.') AS NUMERIC) AS INT)
END AS age,
CASE 
	WHEN LOWER(TRIM(pays)) IN ('fr', 'france') THEN 'France'
	ELSE INITCAP(LOWER(TRIM(pays)))
END AS country
FROM raw_clients),
anti_duplicate AS (
SELECT *, ROW_NUMBER()
OVER(PARTITION BY client_id, email ORDER BY registration_date DESC NULLS LAST) 
AS rn 
FROM clean)
SELECT
client_id,
full_name,
email,
city,
registration_date,
age,
country 
FROM anti_duplicate
WHERE rn = 1;