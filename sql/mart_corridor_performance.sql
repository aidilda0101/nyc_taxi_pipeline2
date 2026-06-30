-- =========================
-- MART: Corridor Performance
-- =========================

CREATE SCHEMA IF NOT EXISTS mart;

DROP TABLE IF EXISTS mart.corridor_performance;

CREATE TABLE mart.corridor_performance AS
SELECT
    pu.borough AS pickup_borough,
    dl.borough AS dropoff_borough,

    COUNT(*) AS trip_count,

    SUM(f.total_amount) AS total_revenue,

    AVG(f.fare_amount) AS avg_fare,
    AVG(f.trip_distance) AS avg_distance,
    AVG(f.trip_duration_minutes) AS avg_duration_min

FROM dw.fact_trips f

JOIN dw.dim_location pu
    ON f.pickup_location_key = pu.location_key

JOIN dw.dim_location dl
    ON f.dropoff_location_key = dl.location_key

GROUP BY
    pu.borough,
    dl.borough

ORDER BY
    total_revenue DESC;

CREATE INDEX idx_corridor_pickup
ON mart.corridor_performance(pickup_borough);

CREATE INDEX idx_corridor_dropoff
ON mart.corridor_performance(dropoff_borough);
