\echo ''
\echo '=============================='
\echo 'Building Data Warehouse'
\echo '=============================='

\i sql/dw_dim_date.sql
\i sql/dw_dimensions.sql
\i sql/dw_fact_trips.sql
\i sql/dw_validation.sql

\i sql/mart_daily_trip_summary.sql
\i sql/mart_hourly_demand.sql
\i sql/mart_corridor_performance.sql
\i sql/mart_payment_summary.sql

\echo ''
\echo 'DW build complete.'
