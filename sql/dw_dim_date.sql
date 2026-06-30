-- =========================================
-- DIM_DATE (DW LAYER)
-- =========================================

-- 1. Schema (если нет)
CREATE SCHEMA IF NOT EXISTS dw;

-- 2. Table
CREATE TABLE IF NOT EXISTS dw.dim_date (
    date_key    INTEGER PRIMARY KEY,
    date        DATE NOT NULL,
    year        SMALLINT,
    quarter     SMALLINT,
    month       SMALLINT,
    month_name  TEXT,
    week        SMALLINT,
    day_of_week SMALLINT,
    day_name    TEXT,
    is_weekend  BOOLEAN
);

-- 3. Clear table (на случай повторного запуска)
TRUNCATE TABLE dw.dim_date;

-- 4. Populate calendar
INSERT INTO dw.dim_date
SELECT
    TO_CHAR(d, 'YYYYMMDD')::INTEGER AS date_key,
    d AS date,

    EXTRACT(YEAR FROM d)::SMALLINT AS year,
    EXTRACT(QUARTER FROM d)::SMALLINT AS quarter,
    EXTRACT(MONTH FROM d)::SMALLINT AS month,

    TRIM(TO_CHAR(d, 'Month')) AS month_name,

    EXTRACT(WEEK FROM d)::SMALLINT AS week,
    EXTRACT(ISODOW FROM d)::SMALLINT AS day_of_week,

    TRIM(TO_CHAR(d, 'Day')) AS day_name,

    (EXTRACT(ISODOW FROM d) IN (6,7)) AS is_weekend

FROM generate_series(
    '2022-01-01'::DATE,
    '2025-12-31'::DATE,
    INTERVAL '1 day'
) AS t(d);
