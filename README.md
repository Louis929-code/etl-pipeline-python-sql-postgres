# Pipeline ETL - Nettoyage & KPI

Pipeline ETL en Python + SQL + PostgreSQL qui transforme 3 tables sales en 3 tables propres, puis calcule 3 tables de KPI pour un dashboard.

## Le probleme

3 tables brutes, avec des donnees sales :
- 5 formats de dates differents ("2026-09-22T23:44:00", "06/03/2026 14:41", "2026-09-12", ...)
- Montants avec "EUR", "e", "," et "." ("19,99 e", "19.99 EUR", ...)
- Vides, "N/A", "NULL", doublons
- Villes en majuscules / minuscules melangees

## La solution

### 1. Nettoyage (3 tables)
- "raw_clients" -> "clients_clean"
- "raw_commandes" -> "orders_clean"
- "raw_events" -> "events_clean"

Nettoyage avec "TRIM", "LOWER", "INITCAP", "TO_DATE", "TO_TIMESTAMP", "NULLIF", "CASE", deduplication avec "ROW_NUMBER() OVER (PARTITION BY ...)".

### 2. KPI (3 tables d'analyse)
- "kpi_per_month" : CA, nb de commandes, panier moyen, nb de clients par mois
- "kpi_per_city" : CA, nb de commandes, nb de clients par ville
- "kpi_per_product" : CA, nb de ventes, panier moyen par produit

### 3. Orchestration
"main.py" lance les 6 fichiers SQL dans l'ordre, avec "DROP TABLE IF EXISTS" pour que la pipeline soit relancable.

## Structure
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


## Comment lancer

"""bash
# 1. Creer l'environnement
python3 -m venv venv
source venv/bin/activate

# 2. Installer les dependances
pip install -r requirements.txt

# 3. Configurer .env
DB_HOST=localhost
DB_NAME=data_eng_db
DB_USER=louis
DB_PASSWORD=...

# 4. Lancer la pipeline
python main.py

Stack
Python (psycopg2)
SQL / PostgreSQL
DBeaver