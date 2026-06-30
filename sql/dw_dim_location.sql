CREATE TABLE IF NOT EXISTS dw.dim_location (
    location_key INTEGER PRIMARY KEY,
    borough TEXT,
    zone TEXT,
    service_zone TEXT
);

INSERT INTO dw.dim_location
SELECT
    LocationID AS location_key,
    Borough,
    Zone,
    service_zone
FROM raw.taxi_zones;
