# ETL pipeline - Cleaning & KPI
ETL pipeline using Python, SQL, and PostgreSQL that transforms 3 messy tables into 3 clean tables, then calculates 3 KPI tables for a dashboard.

## The problem
3 raw tables containing messy data:
- 5 different date formats ("2026-09-22T23:44:00", "06/03/2026 14:41", "2026-09-12", ...)
- Amounts including "EUR", "e", ",", and "." ("19,99 e", "19.99 EUR", ...)
- Empty values, "N/A", "NULL", and duplicates
- City names with a mix of uppercase and lowercase letters
## The solution

### 1. Cleaning (3 tables)
- "raw_clients" -> "clients_clean"
- "raw_orders" -> "orders_clean"
- "raw_events" -> "events_clean"

Clean using "TRIM", "LOWER", "INITCAP", "TO_DATE", "TO_TIMESTAMP", "NULLIF", "CASE", deduplication using "ROW_NUMBER() OVER (PARTITION BY ...)".

### 2. KPI (3 analysis tables)
- "kpi_per_month": revenue, number of orders, average basket size, number of customers per month
- "kpi_per_city" : Revenue, number of orders, and number of customers by city
- "kpi_per_product" : Revenue, number of sales, average basket value per product

### 3. Orchestration
"main.py" executes the 6 SQL files in order, using "DROP TABLE IF EXISTS" so that the pipeline can be re-run.

## Structure
```
.
├── main.py
├── requirements.txt
├── .env
├── sql/
│ ├── 01_clients_clean.sql
│ ├── 02_orders_clean.sql
│ ├── 03_events_clean.sql
│ ├── kpi_per_month.sql
│ ├── kpi_per_city.sql
│ └── kpi_per_product.sql
```

## How to launch
```bash

# 1. Create the environment
python3 -m venv venv
source venv/bin/activate

# 2. Install dependencies
pip install -r requirements.txt

# 3. Configure .env
DB_HOST=localhost
DB_NAME=data_eng_db
DB_USER=louis
DB_PASSWORD=...

# 4. Launch the pipeline
python main.py
```

## Stack
- Python (psycopg2)
- SQL / PostgreSQL
- DBeaver
