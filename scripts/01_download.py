import requests
import pandas as pd
from tqdm import tqdm
from pathlib import Path

# Download Parquet file
URL = "https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2023-01.parquet"
dest = Path("data/raw/yellow_tripdata_2023-01.parquet")
dest.parent.mkdir(parents=True, exist_ok=True)

with requests.get(URL, stream=True) as r:
    total = int(r.headers.get("content-length", 0))

    with open(dest, "wb") as f, tqdm(total=total, unit="B", unit_scale=True) as bar:
        for chunk in r.iter_content(65536):
            f.write(chunk)
            bar.update(len(chunk))

# Download zone lookup CSV
csv_url = "https://d37ci6vzurychx.cloudfront.net/misc/taxi_zone_lookup.csv"
csv_dest = Path("data/raw/taxi_zone_lookup.csv")

with requests.get(csv_url, stream=True) as r:
    total = int(r.headers.get("content-length", 0))

    with open(csv_dest, "wb") as f, tqdm(total=total, unit="B", unit_scale=True) as bar:
        for chunk in r.iter_content(65536):
            f.write(chunk)
            bar.update(len(chunk))

# Inspect Parquet
df = pd.read_parquet(dest)

print(df.dtypes)
print(df.shape)
print(df.head())

# Null values
nulls = df.isnull().sum()

with open("data/raw/null_summary.txt", "w") as f:
    f.write(df.isnull().sum().to_string())

print(nulls)

# Save null summary
notes = Path("notes")
notes.mkdir(exist_ok=True)

with open(notes / "null_summary.txt", "w") as f:
    f.write(nulls.to_string())
