import pandas as pd
from sqlalchemy import create_engine

# подключение к Postgres
engine = create_engine(
    "postgresql+psycopg2://pipeline_user:changeme@localhost:5432/pipeline_db"
)

# читаем CSV
df = pd.read_csv("data/raw/taxi_zone_lookup.csv")

# приводим названия колонок к нижнему регистру
df.columns = [c.lower() for c in df.columns]

# загружаем в RAW (append, НЕ replace!)
df.to_sql(
    "taxi_zones",
    engine,
    schema="raw",
    if_exists="append",   # ✔ только вставка
    index=False,
    method="multi",
    chunksize=1000
)
print("Zones loaded:", len(df))
