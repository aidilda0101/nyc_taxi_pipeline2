-- Query 1: Count trips where pickup_hour = 8 (morning rush).
-- Execution Time (Before): 403.517 ms
-- Execution Time (After): 44.885 ms (After: B-tree index)

EXPLAIN ANALYZE
SELECT COUNT(*)
FROM dw.fact_trips
WHERE pickup_hour = 8;


-- Query 2: Find all trips with pickup_location_key = 161 (Midtown Center)
-- ordered by total_amount DESC, returning the top 100.
-- Execution Time (Before): 864.616 ms
-- Execution Time (After): 25.587 ms (After: Create index)

EXPLAIN ANALYZE
SELECT *
FROM dw.fact_trips
WHERE pickup_location_key = 161
ORDER BY total_amount DESC
LIMIT 100;


-- Query 3: Join fact_trips to dim_date and filter for January Fridays.
-- Execution Time (Before): 353.941 ms
-- Execution Time (After): 507.975 ms (After: Create index for Join)
EXPLAIN ANALYZE
SELECT COUNT(*)
FROM dw.fact_trips f
JOIN dw.dim_date d
    ON f.pickup_date_key = d.date_key
WHERE d.month = 1
  AND d.day_name = 'Friday';


-- Query 4: Partial index on airport trips.
-- Execution Time: 0.219 ms

EXPLAIN ANALYZE
SELECT *
FROM dw.fact_trips
WHERE is_airport_trip = TRUE
AND pickup_location_key = 132;

-- Query 5
-- Execution Time: 
SELECT schemaname,
       tablename,
       indexname
FROM pg_indexes
WHERE schemaname = 'dw';


--next
SELECT
    pg_size_pretty(pg_relation_size('dw.fact_trips'));


--next
SELECT
    indexrelname,
    pg_size_pretty(pg_relation_size(indexrelid))
FROM pg_stat_user_indexes
WHERE schemaname='dw';


-- Conclusion
--
-- B-tree and composite indexes significantly reduced execution time for
-- selective queries by replacing sequential scans with index-based scans.
-- The composite index provided the largest improvement for filtering and
-- sorting together. The join index did not improve performance because the
-- query still processed a large portion of the table, making a sequential
-- scan more efficient. Indexes improve read performance but consume disk
-- space and increase the cost of INSERT, UPDATE, and DELETE operations.
