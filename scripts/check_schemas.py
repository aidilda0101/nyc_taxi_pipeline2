import pandas as pd
from sqlalchemy import create_engine
import os
from dotenv import load_dotenv

load_dotenv()

pg = create_engine(
    f"postgresql://{os.getenv('PG_USER')}:{os.getenv('PG_PASS')}@"
    f"{os.getenv('PG_HOST')}/{os.getenv('PG_DB')}"
)

MARTS = [
    "mart.daily_trip_summary",
    "mart.hourly_demand",
    "mart.corridor_performance",
    "mart.payment_summary"
]

for table in MARTS:
    df = pd.read_sql(f"SELECT * FROM {table} LIMIT 5", pg)

    print("\n====================")
    print(table)
    print("====================")
    print(df.dtypes)
    print(df.head(2))

