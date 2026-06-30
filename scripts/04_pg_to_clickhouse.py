from clickhouse_driver import Client
from sqlalchemy import create_engine
import pandas as pd
import math
import os
from dotenv import load_dotenv

load_dotenv()

pg = create_engine(
    f"postgresql://{os.getenv('PG_USER')}:{os.getenv('PG_PASS')}@"
    f"{os.getenv('PG_HOST')}/{os.getenv('PG_DB')}"
)

ch = Client(
    host=os.getenv('CH_HOST'),
    database=os.getenv('CH_DB')
)

MARTS = [
    ("mart.daily_trip_summary", "analytics.daily_trip_summary"),
    ("mart.hourly_demand", "analytics.hourly_demand"),
    ("mart.corridor_performance", "analytics.corridor_performance"),
    ("mart.payment_summary", "analytics.payment_summary"),
]

NULLABLE_STRING_COLUMNS = {"borough", "zone", "payment_type_desc"}


def is_missing(x):
    if x is None:
        return True
    if isinstance(x, float) and math.isnan(x):
        return True
    if x is pd.NaT:
        return True
    try:
        if pd.isna(x):
            return True
    except (TypeError, ValueError):
        pass
    return False


def normalize(df: pd.DataFrame) -> pd.DataFrame:
    for col in df.columns:
        col_lower = col.lower()

        if col_lower.endswith("_key"):
            df[col] = df[col].apply(lambda x: None if is_missing(x) else int(x))
            continue

        if "date" in col_lower:
            df[col] = pd.to_datetime(df[col], errors="coerce").dt.date
            continue

        dtype = df[col].dtype

        if dtype == bool:
            df[col] = df[col].astype("int8")
            continue

        if pd.api.types.is_integer_dtype(dtype):
            df[col] = df[col].apply(lambda x: None if is_missing(x) else int(x))
            continue

        if pd.api.types.is_float_dtype(dtype):
            df[col] = df[col].apply(lambda x: None if is_missing(x) else float(x))
            continue

        if pd.api.types.is_datetime64_any_dtype(dtype):
            continue

        # всё остальное (object, string, category и т.д.) считаем текстом
        if col_lower in NULLABLE_STRING_COLUMNS:
            df[col] = df[col].apply(lambda x: None if is_missing(x) else str(x))
        else:
            df[col] = df[col].apply(lambda x: '' if is_missing(x) else str(x))

    return df


def clean_value(x):
    if x is None:
        return None
    if isinstance(x, float) and math.isnan(x):
        return None
    if x is pd.NaT:
        return None
    return x


for pg_table, ch_table in MARTS:
    print(f"\nLoading {pg_table} → {ch_table}")

    df = pd.read_sql(f"SELECT * FROM {pg_table}", pg)
    df = normalize(df)

    rows = []
    for row in df.itertuples(index=False, name=None):
        rows.append(tuple(clean_value(v) for v in row))

    ch.execute(f"TRUNCATE TABLE {ch_table}")
    ch.execute(f"INSERT INTO {ch_table} VALUES", rows)

    print(f"{ch_table}: {len(rows)} rows copied")
