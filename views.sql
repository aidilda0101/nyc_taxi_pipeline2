CREATE VIEW dw.v_trips_enriched AS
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



--View 2

CREATE VIEW dw.v_airport_trips AS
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


--Activate view 1
SELECT *
FROM dw.v_trips_enriched
LIMIT 10;


--Activate view 2
SELECT *
FROM dw.v_airport_trips
LIMIT 10;
