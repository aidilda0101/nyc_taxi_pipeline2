-- =========================
-- FACT TABLE
-- =========================

DROP TABLE IF EXISTS dw.fact_trips;

CREATE TABLE dw.fact_trips (
    trip_id               BIGSERIAL PRIMARY KEY,

    pickup_date_key       INTEGER,
    dropoff_date_key      INTEGER,

    pickup_location_key   INTEGER,
    dropoff_location_key  INTEGER,

    payment_type_key      SMALLINT,
    rate_code_key         SMALLINT,

    pickup_datetime       TIMESTAMP,
    dropoff_datetime      TIMESTAMP,
    pickup_hour           SMALLINT,

    passenger_count       SMALLINT,
    trip_distance         NUMERIC(8,2),
    trip_duration_minutes NUMERIC(10,2),

    fare_amount           NUMERIC(10,2),
    tip_amount            NUMERIC(10,2),
    total_amount          NUMERIC(10,2),

    is_airport_trip       BOOLEAN
);

-- =========================
-- INSERT WITH DQ FILTERS
-- =========================

INSERT INTO dw.fact_trips (
    pickup_date_key,
    dropoff_date_key,

    pickup_location_key,
    dropoff_location_key,

    payment_type_key,
    rate_code_key,

    pickup_datetime,
    dropoff_datetime,
    pickup_hour,

    passenger_count,
    trip_distance,
    trip_duration_minutes,

    fare_amount,
    tip_amount,
    total_amount,

    is_airport_trip
)

SELECT
    -- date keys
    TO_CHAR(t.tpep_pickup_datetime, 'YYYYMMDD')::INT,
    TO_CHAR(t.tpep_dropoff_datetime, 'YYYYMMDD')::INT,

    -- dimensions (safe join)
    COALESCE(pu.location_key, -1),
    COALESCE(dl.location_key, -1),

    -- SAFE numeric conversion (fix for "1.0" issue)
    COALESCE(NULLIF(t.payment_type, '')::FLOAT::INT, -1),
    COALESCE(NULLIF(t."RatecodeID", '')::FLOAT::INT, -1),

    -- timestamps
    t.tpep_pickup_datetime,
    t.tpep_dropoff_datetime,
    EXTRACT(HOUR FROM t.tpep_pickup_datetime),

    -- measures
    t.passenger_count,
    t.trip_distance,

    EXTRACT(EPOCH FROM (t.tpep_dropoff_datetime - t.tpep_pickup_datetime)) / 60.0,

    t.fare_amount,
    t.tip_amount,
    t.total_amount,

    -- airport flag
    CASE
        WHEN t."PULocationID" IN (132, 138, 1)
          OR t."DOLocationID" IN (132, 138, 1)
        THEN TRUE
        ELSE FALSE
    END

FROM raw.taxi_trips t

-- =========================
-- DIMENSIONS
-- =========================

LEFT JOIN dw.dim_location pu
    ON t."PULocationID" = pu.location_key

LEFT JOIN dw.dim_location dl
    ON t."DOLocationID" = dl.location_key

LEFT JOIN dw.dim_payment_type pt
    ON COALESCE(NULLIF(t.payment_type, '')::FLOAT::INT, -1)
       = pt.payment_type_key

LEFT JOIN dw.dim_rate_code rc
    ON COALESCE(NULLIF(t."RatecodeID", '')::FLOAT::INT, -1)
       = rc.rate_code_key

-- =========================
-- DATA QUALITY FILTERS
-- =========================

WHERE
    t.tpep_pickup_datetime IS NOT NULL
    AND t.tpep_dropoff_datetime IS NOT NULL
    AND t.tpep_dropoff_datetime > t.tpep_pickup_datetime
    AND t.fare_amount >= 0
    AND t.trip_distance > 0
    AND t.trip_distance < 500

    -- keep only dates covered by dim_date
    AND t.tpep_pickup_datetime >= DATE '2022-01-01'
    AND t.tpep_pickup_datetime < DATE '2026-01-01'

    AND t.tpep_dropoff_datetime >= DATE '2022-01-01'
    AND t.tpep_dropoff_datetime < DATE '2026-01-01';
