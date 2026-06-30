pipeline_db=# EXPLAIN ANALYZE
SELECT month,
       SUM(trip_count),
       AVG(avg_fare)
FROM mart.daily_trip_summary
GROUP BY month;
                                                       QUERY PLAN
------------------------------------------------------------------------------------------------------------------------
 HashAggregate  (cost=1.59..2.10 rows=34 width=66) (actual time=0.172..0.175 rows=4.00 loops=1)
   Group Key: month
   Batches: 1  Memory Usage: 32kB
   Buffers: shared hit=1
   ->  Seq Scan on daily_trip_summary  (cost=0.00..1.34 rows=34 width=42) (actual time=0.022..0.023 rows=34.00 loops=1)
         Buffers: shared hit=1
 Planning:
   Buffers: shared hit=116
 Planning Time: 0.867 ms
 Execution Time: 0.459 ms
(10 rows)

pipeline_db=#

DESKTOP-BB36SB3.localdomain :) SELECT month,
       sum(trip_count),
       avg(avg_fare)
FROM analytics.daily_trip_summary
GROUP BY month;

SELECT
    month,
    sum(trip_count),
    avg(avg_fare)
FROM analytics.daily_trip_summary
GROUP BY month

Query id: 89df8c00-ead5-40e8-a464-7db9fbc63ecf

   ┌─month─┬─sum(trip_count)─┬──────avg(avg_fare)─┐
1. │     1 │         2998684 │   18.6893521818948 │
2. │     2 │              10 │              22.02 │
3. │    10 │               6 │ 48.166666666666664 │
4. │    12 │              25 │             16.628 │
   └───────┴─────────────────┴────────────────────┘

4 rows in set. Elapsed: 0.016 sec.

DESKTOP-BB36SB3.localdomain :)
