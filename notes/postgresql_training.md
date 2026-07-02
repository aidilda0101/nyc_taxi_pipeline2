# PostgreSQL Integrity & Performance

## Exercise 1 — Primary Keys & Deduplication

### Objective

Understand why a table should have a PRIMARY KEY and how to identify and remove duplicate rows.

---

### Task 1

Inserted one duplicate row into `raw.taxi_trips`.

```sql
INSERT INTO raw.taxi_trips
SELECT *
FROM raw.taxi_trips
LIMIT 1;
```

---

### Task 2

Found duplicate rows using a natural key.

```sql
SELECT
    tpep_pickup_datetime,
    "PULocationID",
    "DOLocationID",
    total_amount,
    COUNT(*) AS duplicate_count
FROM raw.taxi_trips
GROUP BY
    tpep_pickup_datetime,
    "PULocationID",
    "DOLocationID",
    total_amount
HAVING COUNT(*) > 1;
```

**Answer:**

I created one duplicate row by inserting an existing trip one additional time.

---

### Task 3

Added a surrogate primary key.

```sql
ALTER TABLE raw.taxi_trips
ADD COLUMN trip_id BIGSERIAL;

ALTER TABLE raw.taxi_trips
ADD CONSTRAINT taxi_trips_pkey PRIMARY KEY (trip_id);
```

**Question**

Does adding a surrogate key prevent duplicates?

**Answer**

No. A surrogate key only assigns a unique identifier to each row. It does not prevent duplicate business records.

---

### Task 4

Removed duplicates using `ctid`.

```sql
DELETE FROM raw.taxi_trips a
USING raw.taxi_trips b
WHERE
    a.ctid < b.ctid
    AND a.tpep_pickup_datetime = b.tpep_pickup_datetime
    AND a."PULocationID" = b."PULocationID"
    AND a."DOLocationID" = b."DOLocationID"
    AND a.total_amount = b.total_amount;
```

---

## Key Concepts

- PRIMARY KEY ensures every row has a unique identifier.
- A surrogate key is a system-generated identifier.
- A natural key is based on business data.
- `ctid` is PostgreSQL's internal row identifier and can be used to remove duplicate rows.



*-*-*-*-*-*-*-*-*-*-*-*-*-
*-*-*--*-*-*-*-*-*-*-*-*-*-

