CREATE TABLE raw.taxi_trips (
    VendorID              TEXT,
    tpep_pickup_datetime  TIMESTAMP,
    tpep_dropoff_datetime TIMESTAMP,
    passenger_count       NUMERIC,
    trip_distance         NUMERIC,
    RatecodeID            TEXT,
    store_and_fwd_flag    TEXT,
    PULocationID          INTEGER,
    DOLocationID          INTEGER,
    payment_type          TEXT,
    fare_amount           NUMERIC,
    extra                 NUMERIC,
    mta_tax               NUMERIC,
    tip_amount            NUMERIC,
    tolls_amount          NUMERIC,
    improvement_surcharge NUMERIC,
    total_amount          NUMERIC,
    congestion_surcharge  NUMERIC,
    airport_fee           NUMERIC,
    _ingested_at          TIMESTAMP DEFAULT NOW()
);

CREATE TABLE raw.taxi_zones (
    LocationID    INTEGER,
    Borough       TEXT,
    Zone          TEXT,
    service_zone  TEXT,
    _ingested_at  TIMESTAMP DEFAULT NOW()
);

