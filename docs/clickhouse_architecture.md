# ClickHouse Architecture

## Architecture Diagram

                    PostgreSQL
                         │
                         ▼
              +----------------------+
              |  pg_fact_trips       |
              | PostgreSQL Engine    |
              +----------------------+
                         │
                         ▼
              +----------------------+
              | daily_trip_summary   |
              | MergeTree            |
              +----------------------+
                 │              │
                 │              │
                 ▼              ▼
        hourly_demand      join_location
          MergeTree         Join Engine
                                │
                                ▼
                            joinGet()

incoming_trips
    MergeTree
         │
         ▼
Materialized View
mv_agg_hourly
         │
         ▼
agg_hourly
SummingMergeTree

---

## Tables

### analytics.pg_fact_trips

**Engine:** PostgreSQL

**Purpose:** Provides live access to PostgreSQL fact data without copying it into ClickHouse.

**ORDER BY:** Not applicable because the table is stored in PostgreSQL.

**Used by:** Materialized Views and analytical queries.

---

### analytics.daily_trip_summary

**Engine:** MergeTree

**Purpose:** Stores daily aggregated taxi statistics.

**ORDER BY:** `(year, month, date_key)`

The sorting key improves filtering by date.

**Used by:** Dashboards and analytical queries.

---

### analytics.hourly_demand

**Engine:** MergeTree

**Purpose:** Stores hourly aggregated demand.

**ORDER BY:** `(date_key, pickup_hour)`

Optimized for hourly reporting.

**Used by:** Dashboard queries and hourly analysis.

---

### analytics.join_location

**Engine:** Join

**Purpose:** Stores an in-memory hash table for instant `joinGet()` lookups.

**ORDER BY:** Not applicable.

**Used by:** `joinGet()` function.

---

### analytics.incoming_trips

**Engine:** MergeTree

**Purpose:** Temporary staging table for incoming trip records before aggregation.

**ORDER BY:** `(pickup_hour, borough)`

Optimized for inserting incoming rows.

**Used by:** Materialized View.

---

### analytics.mv_agg_hourly

**Engine:** Materialized View

**Purpose:** Automatically aggregates incoming rows and writes results into `agg_hourly`.

**ORDER BY:** Not applicable.

**Used by:** Automatic data pipeline.

---

### analytics.agg_hourly

**Engine:** SummingMergeTree

**Purpose:** Stores pre-aggregated hourly statistics for dashboards.

**ORDER BY:** `(pickup_hour, borough)`

Optimized for hourly analytical queries.

**Used by:** Dashboard reports.

---

## Data Flow

```
PostgreSQL
      │
      ▼
pg_fact_trips
      │
      ▼
daily_trip_summary
      │
      ├────────► join_location (joinGet)
      │
      ▼
incoming_trips
      │
      ▼
Materialized View
      │
      ▼
agg_hourly
      │
      ▼
Dashboard
```

---

## Scaling to 100× More Data

If the pipeline needed to process 100× more data, I would:

- partition tables by month to reduce scanned partitions;
- choose an `ORDER BY` key based on the most common filtering columns;
- add Skip Indexes for frequently filtered attributes;
- replace MergeTree with ReplicatedMergeTree in a clustered environment;
- distribute data across multiple nodes using Distributed tables.

These changes would reduce disk reads, improve partition pruning, and allow ClickHouse to scale horizontally while maintaining high query performance.
