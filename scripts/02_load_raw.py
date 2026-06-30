import os
import pandas as pd
import pyarrow.parquet as pq
import numpy as np
from sqlalchemy import create_engine
from dotenv import load_dotenv
from datetime import datetime

load_dotenv()

engine = create_engine(
    f"postgresql://{os.getenv('PG_USER')}:{os.getenv('PG_PASS')}"
    f"@{os.getenv('PG_HOST')}:{os.getenv('PG_PORT')}/{os.getenv('PG_DB')}"
)

FILE = "data/raw/yellow_tripdata_2023-01.parquet"

pf = pq.ParquetFile(FILE)

BATCH_SIZE = 100_000

total_loaded = 0

for i, batch in enumerate(pf.iter_batches(batch_size=BATCH_SIZE)):
    df = batch.to_pandas()

    # metadata column
    df["_ingested_at"] = datetime.now()

    # optional: fix column naming issues (safe)
    df.columns = [c.strip() for c in df.columns]

    # insert
    df.to_sql(
        "taxi_trips",
        schema="raw",
        con=engine,
        if_exists="append",
        index=False,
        method="multi",
        chunksize=10_000
    )

    total_loaded += len(df)
    print(f"Loaded chunk {i+1} | rows: {len(df)} | total: {total_loaded}")

print(f"✅ DONE. TOTAL ROWS LOADED: {total_loaded}")
