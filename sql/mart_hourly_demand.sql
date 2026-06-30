-- ==========================================
-- HOURLY DEMAND MART
-- ==========================================

CREATE SCHEMA IF NOT EXISTS mart;

DROP TABLE IF EXISTS mart.hourly_demand;

CREATE TABLE mart.hourly_demand AS

SELECT
    d.date_key,
    d.date,

    f.pickup_hour,

    l.location_key,
    l.borough,
    l.zone,

    COUNT(*)            AS trip_count,
    AVG(f.fare_amount)  AS avg_fare,
    SUM(f.total_amount) AS total_revenue

FROM dw.fact_trips f

JOIN dw.dim_date d
    ON f.pickup_date_key = d.date_key

JOIN dw.dim_location l
    ON f.pickup_location_key = l.location_key

GROUP BY
    d.date_key,
    d.date,
    f.pickup_hour,
    l.location_key,
    l.borough,
    l.zone

ORDER BY
    d.date,
    f.pickup_hour,
    l.borough,
    l.zone;


-- ==========================================
-- INDEXES
-- ==========================================

CREATE INDEX idx_hourly_demand_date
ON mart.hourly_demand(date_key);

CREATE INDEX idx_hourly_demand_hour
ON mart.hourly_demand(pickup_hour);

CREATE INDEX idx_hourly_demand_location
ON mart.hourly_demand(location_key);
