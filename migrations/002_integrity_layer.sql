-- ============================================================================
-- File: migrations/002_integrity_layer.sql
--
-- Purpose:
-- Apply the integrity layer for the NYC Taxi Data Warehouse.
--
-- This migration adds:
--   - Data integrity constraints
--   - Foreign key relationships
--   - Performance indexes
--   - Analytical views
--   - Materialized views
--   - BI security layer
--
-- The migration is designed to be idempotent where possible.
-- Safe to execute multiple times.
-- ============================================================================



-- ============================================================================
-- SECTION 1
-- Drop old objects
-- ============================================================================

-- Drop analytical views if they already exist.
DROP VIEW IF EXISTS dw.v_trips_bi CASCADE;
DROP VIEW IF EXISTS dw.v_airport_trips CASCADE;
DROP VIEW IF EXISTS dw.v_trips_enriched CASCADE;

-- Drop materialized view if it already exists.
DROP MATERIALIZED VIEW IF EXISTS dw.mv_trips_enriched CASCADE;



-- ============================================================================
-- Remove integrity constraints if they already exist.
-- ============================================================================

ALTER TABLE dw.fact_trips
DROP CONSTRAINT IF EXISTS chk_fare_non_negative;

ALTER TABLE dw.fact_trips
DROP CONSTRAINT IF EXISTS chk_valid_trip_time;

ALTER TABLE dw.fact_trips
DROP CONSTRAINT IF EXISTS chk_trip_distance;

ALTER TABLE dw.fact_trips
DROP CONSTRAINT IF EXISTS fk_fact_pickup_location;

-- Drop indexes created during the workshop.
DROP INDEX IF EXISTS dw.idx_fact_trips_pickup_hour;
DROP INDEX IF EXISTS dw.idx_fact_trips_pickup_location_total;
DROP INDEX IF EXISTS dw.idx_fact_trips_pickup_date;
DROP INDEX IF EXISTS dw.idx_airport_trips;


-- ============================================================================
-- SECTION 2
-- Create integrity constraints
-- ============================================================================

-- Prevent negative fare amounts.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'chk_fare_non_negative'
    ) THEN

        ALTER TABLE dw.fact_trips
        ADD CONSTRAINT chk_fare_non_negative
        CHECK (fare_amount >= 0);

    END IF;
END $$;



-- Ensure every trip ends after it starts.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'chk_valid_trip_time'
    ) THEN

        ALTER TABLE dw.fact_trips
        ADD CONSTRAINT chk_valid_trip_time
        CHECK (dropoff_datetime > pickup_datetime);

    END IF;
END $$;



-- Prevent impossible trip distances.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'chk_trip_distance'
    ) THEN

        ALTER TABLE dw.fact_trips
        ADD CONSTRAINT chk_trip_distance
        CHECK (
            trip_distance BETWEEN 0 AND 1000
        );

    END IF;
END $$;



-- Every trip must have a pickup timestamp.
ALTER TABLE dw.fact_trips
ALTER COLUMN pickup_datetime
SET NOT NULL;



-- Every trip must have a total amount.
ALTER TABLE dw.fact_trips
ALTER COLUMN total_amount
SET NOT NULL;



-- Pickup location must exist in dim_location.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conname = 'fk_fact_pickup_location'
    ) THEN

        ALTER TABLE dw.fact_trips
        ADD CONSTRAINT fk_fact_pickup_location
        FOREIGN KEY (pickup_location_key)
        REFERENCES dw.dim_location(location_key)
        ON DELETE SET NULL;

    END IF;
END $$;


-- ============================================================================
-- SECTION 3
-- Create indexes
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Speeds up filtering by pickup hour.
-- Used for rush-hour analytics.
-- ----------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_fact_trips_pickup_hour
ON dw.fact_trips (pickup_hour);


-- ----------------------------------------------------------------------------
-- Speeds up queries filtering by pickup location
-- and ordering by total_amount.
-- ----------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_fact_trips_pickup_location_total
ON dw.fact_trips (
    pickup_location_key,
    total_amount DESC
);


-- ----------------------------------------------------------------------------
-- Improves joins between fact_trips and dim_date.
-- ----------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_fact_trips_pickup_date
ON dw.fact_trips (pickup_date_key);


-- ----------------------------------------------------------------------------
-- Partial index for airport trips only.
-- Saves disk space while accelerating airport reports.
-- ----------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS idx_airport_trips
ON dw.fact_trips (pickup_location_key)
WHERE is_airport_trip = TRUE;

-- ============================================================================
-- SECTION 4
-- Create analytical views
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Enriched trips view.
-- Joins the fact table with dimension tables to provide
-- human-readable values for BI and analytics.
-- ----------------------------------------------------------------------------

CREATE OR REPLACE VIEW dw.v_trips_enriched AS
SELECT
    f.trip_id,

    d.date,
    d.day_name,
    d.month_name,

    pl.borough AS pickup_borough,
    pl.zone AS pickup_zone,

    dl.borough AS dropoff_borough,
    dl.zone AS dropoff_zone,

    p.payment_type_desc,
    r.rate_code_desc,

    f.pickup_datetime,
    f.dropoff_datetime,

    f.passenger_count,
    f.trip_distance,
    f.trip_duration_minutes,

    f.fare_amount,
    f.tip_amount,
    f.total_amount,

    f.is_airport_trip

FROM dw.fact_trips f

JOIN dw.dim_date d
ON f.pickup_date_key = d.date_key

JOIN dw.dim_location pl
ON f.pickup_location_key = pl.location_key

JOIN dw.dim_location dl
ON f.dropoff_location_key = dl.location_key

JOIN dw.dim_payment_type p
ON f.payment_type_key = p.payment_type_key

JOIN dw.dim_rate_code r
ON f.rate_code_key = r.rate_code_key;



-- ----------------------------------------------------------------------------
-- Airport trips view.
-- Returns only airport trips with the most useful reporting columns.
-- ----------------------------------------------------------------------------

CREATE OR REPLACE VIEW dw.v_airport_trips AS
SELECT
    f.trip_id,

    pl.borough AS pickup_borough,
    pl.zone AS pickup_zone,

    dl.borough AS dropoff_borough,
    dl.zone AS dropoff_zone,

    f.pickup_datetime,
    f.dropoff_datetime,

    f.trip_duration_minutes,

    f.fare_amount,
    f.tip_amount,
    f.total_amount

FROM dw.fact_trips f

JOIN dw.dim_location pl
ON f.pickup_location_key = pl.location_key

JOIN dw.dim_location dl
ON f.dropoff_location_key = dl.location_key

WHERE f.is_airport_trip = TRUE;



-- ----------------------------------------------------------------------------
-- BI View.
-- Hides financial columns from BI analysts.
-- ----------------------------------------------------------------------------

CREATE OR REPLACE VIEW dw.v_trips_bi AS
SELECT
    trip_id,
    date,
    day_name,
    month_name,

    pickup_borough,
    pickup_zone,

    dropoff_borough,
    dropoff_zone,

    payment_type_desc,
    rate_code_desc,

    pickup_datetime,
    dropoff_datetime,

    passenger_count,
    trip_distance,
    trip_duration_minutes,

    is_airport_trip

FROM dw.v_trips_enriched;


-- ============================================================================
-- SECTION 5
-- Materialized View
-- ============================================================================

-- Recreate the materialized view.
DROP MATERIALIZED VIEW IF EXISTS dw.mv_trips_enriched;

CREATE MATERIALIZED VIEW dw.mv_trips_enriched AS
SELECT *
FROM dw.v_trips_enriched;


-- Required for REFRESH MATERIALIZED VIEW CONCURRENTLY.
CREATE UNIQUE INDEX IF NOT EXISTS mv_trips_enriched_trip_id_idx
ON dw.mv_trips_enriched (trip_id);



-- ============================================================================
-- SECTION 6
-- BI Security
-- ============================================================================

-- Create BI role if it does not already exist.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_roles
        WHERE rolname = 'bi_analyst'
    ) THEN
        CREATE ROLE bi_analyst LOGIN;
    END IF;
END $$;


-- Allow the BI analyst to use the DW schema.
GRANT USAGE ON SCHEMA dw TO bi_analyst;


-- Allow reading only from the BI view.
GRANT SELECT
ON dw.v_trips_bi
TO bi_analyst;


-- Prevent direct access to the fact table.
REVOKE ALL
ON dw.fact_trips
FROM bi_analyst;
