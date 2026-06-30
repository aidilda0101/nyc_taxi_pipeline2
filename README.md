# NYC Taxi Data Engineering Pipeline

## Project Overview

This project implements an end-to-end data engineering pipeline using the NYC Yellow Taxi dataset.

The pipeline performs the following tasks:

* Downloads raw NYC Taxi trip data.
* Loads raw data into PostgreSQL.
* Cleans and transforms the data into a dimensional Data Warehouse.
* Builds analytical data marts.
* Copies the marts into ClickHouse for OLAP analytics.
* Validates data consistency across all pipeline layers.

The project demonstrates a complete ELT workflow using Python, PostgreSQL, and ClickHouse.

---

# Architecture

```
NYC Taxi Parquet Files
          │
          ▼
 scripts/01_download.py
          │
          ▼
 PostgreSQL (raw schema)
          │
          ▼
 Data Quality Validation
          │
          ▼
 Data Warehouse (dw schema)
          │
          ▼
 Data Marts (mart schema)
          │
          ▼
 scripts/04_pg_to_clickhouse.py
          │
          ▼
 ClickHouse (analytics schema)
          │
          ▼
 scripts/05_reconcile.py
```

---

# Project Structure

```
nyc_taxi_pipeline2/

├── data/
├── notes/
├── scripts/
│   ├── 01_download.py
│   ├── 02_load_raw.py
│   ├── 04_pg_to_clickhouse.py
│   ├── 05_reconcile.py
│   ├── load_zones.py
│   └── run_pipeline.sh
│
├── sql/
│   ├── raw_tables.sql
│   ├── dw_dimensions.sql
│   ├── dw_fact_trips.sql
│   ├── dw_validation.sql
│   ├── mart_daily_trip_summary.sql
│   ├── mart_hourly_demand.sql
│   ├── mart_corridor_performance.sql
│   └── mart_payment_summary.sql
│
├── README.md
└── requirements.txt
```

---

# Technologies

* Python 3
* PostgreSQL
* ClickHouse
* Pandas
* SQLAlchemy
* clickhouse-driver
* python-dotenv
* psycopg2
* PyArrow

---

# Prerequisites

Install:

* Python 3
* PostgreSQL
* ClickHouse

Clone the repository:

```bash
git clone <repository_url>
cd nyc_taxi_pipeline2
```

Create a virtual environment:

```bash
python -m venv .venv
```

Activate it.

Linux/macOS

```bash
source .venv/bin/activate
```

Windows

```powershell
.venv\Scripts\activate
```

Install dependencies:

```bash
pip install -r requirements.txt
```

---

# Environment Variables

Create a `.env` file in the project root.

Example:

```env
PG_HOST=localhost
PG_DB=pipeline_db
PG_USER=postgres
PG_PASS=your_password

CH_HOST=localhost
CH_DB=analytics
CH_USER=default
CH_PASS=
```

---

# Running the Pipeline

Run the scripts in the following order.

## 1. Download source files

```bash
python scripts/01_download.py
```

Downloads:

* NYC Yellow Taxi trip data
* Taxi Zone Lookup

---

## 2. Load raw data

```bash
python scripts/02_load_raw.py
```

Loads the raw dataset into PostgreSQL.

---

## 3. Build the Data Warehouse

Execute the SQL scripts:

```bash
psql pipeline_db -f sql/raw_tables.sql
psql pipeline_db -f sql/dw_dimensions.sql
psql pipeline_db -f sql/dw_fact_trips.sql
psql pipeline_db -f sql/mart_daily_trip_summary.sql
psql pipeline_db -f sql/mart_hourly_demand.sql
psql pipeline_db -f sql/mart_corridor_performance.sql
psql pipeline_db -f sql/mart_payment_summary.sql
```

---

## 4. Copy marts into ClickHouse

```bash
python scripts/04_pg_to_clickhouse.py
```

Copies every analytical mart from PostgreSQL into ClickHouse.

---

## 5. Validate the pipeline

```bash
python scripts/05_reconcile.py
```

Validation checks include:

* raw row count ≥ DW row count
* DW revenue = Mart revenue
* PostgreSQL Mart revenue = ClickHouse revenue
* PostgreSQL and ClickHouse row counts are identical

---

## Run Everything

```bash
bash scripts/run_pipeline.sh
```

---

# Data Warehouse Schema

The warehouse follows a Star Schema.

Dimension tables:

* dim_date
* dim_location
* dim_payment_type
* dim_rate_code

Fact table:

* fact_trips

Data marts:

* daily_trip_summary
* hourly_demand
* corridor_performance
* payment_summary

---

# Data Quality Rules

The following validation rules are applied:

* Remove rows with invalid pickup/dropoff timestamps.
* Remove rows with negative trip distance.
* Remove rows with negative fare amounts.
* Remove rows with invalid passenger counts.
* Exclude records failing business validation rules.
* Convert Boolean values to integers before ClickHouse loading.
* Handle NULL values before insertion into ClickHouse.

---

# Validation Results

The reconciliation script verifies:

* Raw layer row count is greater than or equal to DW row count.
* Revenue totals match across DW and Mart layers.
* PostgreSQL and ClickHouse contain identical mart data.

All validation checks passed successfully.

---

# PostgreSQL vs ClickHouse Benchmark

A benchmark comparing PostgreSQL and ClickHouse execution times is available in:

```
notes/benchmark.md
```

The benchmark demonstrates that ClickHouse executes analytical aggregation queries faster than PostgreSQL due to its column-oriented storage engine.

---

# What I'd Do Differently With More Time

* Implement incremental loading instead of rebuilding tables.
* Add orchestration using Apache Airflow.
* Containerize the pipeline using Docker.
* Add automated unit and integration tests.
* Store secrets using a secure secret manager instead of a local `.env` file.
* Implement monitoring and alerting for pipeline failures.
* Build dashboards in Grafana or Apache Superset.

---

# Author

Myltykbayev Aidilda
Data Engineering Pipeline Project

Built using Python, PostgreSQL, and ClickHouse.
