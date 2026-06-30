-- =========================
-- PAYMENT SUMMARY MART
-- =========================

CREATE SCHEMA IF NOT EXISTS mart;

DROP TABLE IF EXISTS mart.payment_summary;

CREATE TABLE mart.payment_summary AS
SELECT
    f.pickup_date_key AS date_key,
    d.date,

    f.payment_type_key,
    p.payment_type_desc,

    COUNT(*) AS trip_count,

    SUM(f.total_amount) AS total_revenue,

    AVG(f.fare_amount) AS avg_fare,

    AVG(f.tip_amount) AS avg_tip,

    ROUND(
        AVG(f.tip_amount) / NULLIF(AVG(f.fare_amount), 0),
        4
    ) AS tip_rate

FROM dw.fact_trips f

JOIN dw.dim_date d
    ON f.pickup_date_key = d.date_key

JOIN dw.dim_payment_type p
    ON f.payment_type_key = p.payment_type_key

GROUP BY
    f.pickup_date_key,
    d.date,
    f.payment_type_key,
    p.payment_type_desc;

CREATE INDEX idx_payment_summary_date
ON mart.payment_summary(date_key);

CREATE INDEX idx_payment_summary_payment
ON mart.payment_summary(payment_type_key);
