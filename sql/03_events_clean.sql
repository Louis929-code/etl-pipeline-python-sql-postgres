DROP TABLE IF EXISTS events_clean;
CREATE TABLE events_clean AS
WITH clean AS (
SELECT
event_id,
client_id,
CASE 
	WHEN LOWER(TRIM(event_type)) IN ('') THEN NULL
	ELSE INITCAP(LOWER(TRIM(event_type)))
END AS event_type,
CASE 
	WHEN TRIM(event_timestamp) ~ '^[0-9]{2}/[0-9]{2}/[0-9]{4} [0-9]{2}:[0-9]{2}$'
	  THEN TO_TIMESTAMP(event_timestamp, 'DD/MM/YYYY HH24:MIN')
	WHEN TRIM(event_timestamp) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}$'
	  THEN TO_TIMESTAMP(event_timestamp, 'YYYY-MM-DD HH24:MIN:SS')
	WHEN TRIM(event_timestamp) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}$'
	  THEN TO_TIMESTAMP(event_timestamp, 'YYYY-MM-DD"T"HH24:MIN:SS')
	WHEN TRIM(event_timestamp) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
	  THEN TO_TIMESTAMP(event_timestamp, 'YYYY-MM-DD')
END AS event_timestamp,
INITCAP(LOWER(TRIM(device))) AS device,
CASE 
	WHEN page = '' THEN NULL
	ELSE LOWER(TRIM(page))
END AS page
FROM raw_events),
anti_duplicate AS (
SELECT *, ROW_NUMBER()
OVER(PARTITION BY event_id, client_id ORDER BY event_timestamp DESC NULLS LAST) 
AS rn 
FROM clean)
SELECT
event_id,
client_id,
event_type,
event_timestamp,
device,
page
FROM anti_duplicate
WHERE rn = 1;