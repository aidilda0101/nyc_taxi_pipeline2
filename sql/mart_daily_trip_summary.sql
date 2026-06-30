-- ==========================================
-- DAILY TRIP SUMMARY MART
-- ==========================================

CREATE SCHEMA IF NOT EXISTS mart;

DROP TABLE IF EXISTS mart.daily_trip_summary;

CREATE TABLE mart.daily_trip_summary AS

SELECT
    d.date_key,
    d.date,
    d.year,
    d.month,
    d.day_of_week,
    d.is_weekend,

    COUNT(*)                     AS trip_count,
    SUM(f.total_amount)          AS total_revenue,
    AVG(f.fare_amount)           AS avg_fare,
    AVG(f.tip_amount)            AS avg_tip,
    AVG(f.trip_distance)         AS avg_distance,
    AVG(f.trip_duration_minutes) AS avg_duration_min,
    SUM(f.passenger_count)       AS total_passengers

FROM dw.fact_trips f

JOIN dw.dim_date d
    ON f.pickup_date_key = d.date_key

GROUP BY
    d.date_key,
    d.date,
    d.year,
    d.month,
    d.day_of_week,
    d.is_weekend

ORDER BY d.date;


-- ==========================================
-- INDEX
-- ==========================================

CREATE UNIQUE INDEX idx_daily_trip_summary_date
ON mart.daily_trip_summary(date_key);
