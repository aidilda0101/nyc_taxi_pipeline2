-- =========================
-- STEP 3 — VALIDATION QUERIES
-- =========================

-- 1. Trips by borough and day of week
-- Проверяем распределение поездок по районам и дням недели

SELECT
    l.borough,
    d.day_name,
    COUNT(*) AS trip_count,
    ROUND(AVG(f.total_amount), 2) AS avg_total
FROM dw.fact_trips f
JOIN dw.dim_date d
    ON f.pickup_date_key = d.date_key
JOIN dw.dim_location l
    ON f.pickup_location_key = l.location_key
GROUP BY l.borough, d.day_name
ORDER BY trip_count DESC
LIMIT 20;


-- =========================
-- 2. ORPHAN KEY CHECK (dim_date)
-- =========================
-- Проверяем, что все pickup_date_key существуют в dim_date

SELECT
    COUNT(*) AS missing_date_keys
FROM dw.fact_trips f
LEFT JOIN dw.dim_date d
    ON f.pickup_date_key = d.date_key
WHERE d.date_key IS NULL;


-- =========================
-- 3. ORPHAN KEY CHECK (locations)
-- =========================
-- Проверяем, что локации не потерялись при join

SELECT
    COUNT(*) AS missing_location_keys
FROM dw.fact_trips f
LEFT JOIN dw.dim_location l
    ON f.pickup_location_key = l.location_key
WHERE l.location_key IS NULL;


-- =========================
-- 4. PAYMENT TYPE ANALYSIS
-- =========================
-- Анализ поведения по типам оплаты

SELECT
    p.payment_type_desc,
    COUNT(*) AS trips,
    ROUND(AVG(f.total_amount), 2) AS avg_total_amount,
    ROUND(AVG(f.tip_amount), 2) AS avg_tip_amount
FROM dw.fact_trips f
JOIN dw.dim_payment_type p
    ON f.payment_type_key = p.payment_type_key
GROUP BY p.payment_type_desc
ORDER BY trips DESC;


-- =========================
-- 5. RATE CODE DISTRIBUTION
-- =========================
-- Проверяем распределение rate codes

SELECT
    r.rate_code_key,
    COUNT(*) AS trips
FROM dw.fact_trips f
JOIN dw.dim_rate_code r
    ON f.rate_code_key = r.rate_code_key
GROUP BY r.rate_code_key
ORDER BY trips DESC;


-- =========================
-- 6. BASIC SANITY CHECKS
-- =========================

-- Total rows in fact table
SELECT COUNT(*) AS total_fact_rows
FROM dw.fact_trips;

-- Check negative / invalid durations (should be 0)
SELECT COUNT(*) AS invalid_duration_trips
FROM dw.fact_trips
WHERE trip_duration_minutes < 0;

-- Check extreme values
SELECT COUNT(*) AS extreme_distance_trips
FROM dw.fact_trips
WHERE trip_distance > 500;
