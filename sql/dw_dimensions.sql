-- =========================
-- SCHEMA
-- =========================
CREATE SCHEMA IF NOT EXISTS dw;

-- =========================
-- DIM DATE (у тебя уже есть, но оставим как reference)
-- =========================
-- (НЕ ПЕРЕСОЗДАВАТЬ если уже есть данные)

-- =========================
-- DIM LOCATION
-- =========================
DROP TABLE IF EXISTS dw.dim_location;

CREATE TABLE dw.dim_location AS
SELECT
    LocationID AS location_key,
    Borough    AS borough,
    Zone       AS zone,
    service_zone
FROM raw.taxi_zones;

-- add unknown row
INSERT INTO dw.dim_location
VALUES (-1, 'Unknown', 'Unknown', 'Unknown');


-- =========================
-- DIM PAYMENT TYPE
-- =========================
DROP TABLE IF EXISTS dw.dim_payment_type;

CREATE TABLE dw.dim_payment_type (
    payment_type_key SMALLINT PRIMARY KEY,
    payment_type_desc TEXT
);

INSERT INTO dw.dim_payment_type VALUES
    (1, 'Credit card'),
    (2, 'Cash'),
    (3, 'No charge'),
    (4, 'Dispute'),
    (5, 'Unknown'),
    (6, 'Voided trip'),
    (-1, 'Unknown');


-- =========================
-- DIM RATE CODE
-- =========================
DROP TABLE IF EXISTS dw.dim_rate_code;

CREATE TABLE dw.dim_rate_code (
    rate_code_key SMALLINT PRIMARY KEY,
    rate_code_desc TEXT
);

INSERT INTO dw.dim_rate_code VALUES
    (1, 'Standard rate'),
    (2, 'JFK'),
    (3, 'Newark'),
    (4, 'Nassau/Westchester'),
    (5, 'Negotiated fare'),
    (6, 'Group ride'),
    (-1, 'Unknown');
