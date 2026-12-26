import psycopg2
import os
from dotenv import load_dotenv 

load_dotenv()

conn = psycopg2.connect(host=os.getenv("DB_HOST"), database=os.getenv("DB_NAME"), user=os.getenv("DB_USER"), password=os.getenv('DB_PASSWORD'))

cur = conn.cursor()

def launch_sql(path):
    with open(path, "r", encoding="utf-8") as f:
        sql = f.read()
    print(f"I am launching {path}...")
    cur.execute(sql)
    conn.commit()
    print(f"OK, {path} is over !")

files = ["sql/01_clients_clean.sql", "sql/02_orders_clean.sql", "sql/03_events_clean.sql", "sql/kpi_per_month.sql", "sql/kpi_per_city.sql", "sql/kpi_per_product.sql"]

for file in files:
    launch_sql(file)

cur.close()
conn.close()
print("Done !")

