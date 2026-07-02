CREATE MATERIALIZED VIEW;
оба EXPLAIN ANALYZE;
REFRESH MATERIALIZED VIEW;
комментарий с выводом.

-- Aggregation through regular View
-- Execution Time: 2871.277 ms

EXPLAIN ANALYZE
SELECT
    pickup_borough,
    COUNT(*) AS trips,
    AVG(total_amount) AS avg_amount
FROM dw.v_trips_enriched
GROUP BY pickup_borough;


-- Aggregation through Materialized View
-- Execution Time: 826.240 ms

EXPLAIN ANALYZE
SELECT
    pickup_borough,
    COUNT(*) AS trips,
    AVG(total_amount) AS avg_amount
FROM dw.mv_trips_enriched
GROUP BY pickup_borough;


-- Conclusion:
-- The Materialized View is significantly faster than the regular View
-- (826.240 ms vs 2871.277 ms). The regular View executes all joins each
-- time it is queried, while the Materialized View stores the precomputed
-- results and only needs to be refreshed when the source data changes.з
