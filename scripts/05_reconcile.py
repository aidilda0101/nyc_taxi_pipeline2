import sys
import os
from sqlalchemy import create_engine, text
from clickhouse_driver import Client
from dotenv import load_dotenv

load_dotenv()

# -----------------------------
# Connections
# -----------------------------
pg = create_engine(
    f"postgresql://{os.getenv('PG_USER')}:{os.getenv('PG_PASS')}@"
    f"{os.getenv('PG_HOST')}/{os.getenv('PG_DB')}"
)

ch = Client(
    host=os.getenv('CH_HOST'),
    database=os.getenv('CH_DB')
)

REVENUE_TOLERANCE = 0.01  # допустимая погрешность для float-сумм


def pg_scalar(sql: str):
    with pg.connect() as conn:
        return conn.execute(text(sql)).scalar()


def ch_scalar(sql: str):
    result = ch.execute(sql)
    return result[0][0]


checks = []

# -----------------------------
# Check 1: raw >= dw (некоторые строки исключены DQ-фильтрами)
# -----------------------------
raw_count = pg_scalar("SELECT COUNT(*) FROM raw.taxi_trips")
dw_count = pg_scalar("SELECT COUNT(*) FROM dw.fact_trips")
checks.append((
    "raw.taxi_trips >= dw.fact_trips (row count)",
    raw_count >= dw_count,
    f"raw={raw_count}, dw={dw_count}"
))

# -----------------------------
# Check 2: dw total_amount SUM ≈ mart.daily_trip_summary total_revenue SUM
# -----------------------------
dw_rev = pg_scalar("SELECT SUM(total_amount) FROM dw.fact_trips") or 0
mart_rev_pg = pg_scalar("SELECT SUM(total_revenue) FROM mart.daily_trip_summary") or 0
checks.append((
    "dw.fact_trips revenue == mart.daily_trip_summary revenue",
    abs(float(dw_rev) - float(mart_rev_pg)) < REVENUE_TOLERANCE,
    f"dw_sum={dw_rev:.2f}, mart_sum={mart_rev_pg:.2f}, diff={abs(float(dw_rev) - float(mart_rev_pg)):.4f}"
))

# -----------------------------
# Check 3: mart PostgreSQL total_revenue SUM == ClickHouse total_revenue SUM
# -----------------------------
ch_rev = ch_scalar("SELECT sum(total_revenue) FROM analytics.daily_trip_summary") or 0
checks.append((
    "mart.daily_trip_summary (PG) revenue == analytics.daily_trip_summary (CH) revenue",
    abs(float(mart_rev_pg) - float(ch_rev)) < REVENUE_TOLERANCE,
    f"pg_sum={mart_rev_pg:.2f}, ch_sum={ch_rev:.2f}, diff={abs(float(mart_rev_pg) - float(ch_rev)):.4f}"
))

# -----------------------------
# Bonus check: row counts across all marts PG vs ClickHouse
# -----------------------------
MARTS = [
    ("mart.daily_trip_summary", "analytics.daily_trip_summary"),
    ("mart.hourly_demand", "analytics.hourly_demand"),
    ("mart.corridor_performance", "analytics.corridor_performance"),
    ("mart.payment_summary", "analytics.payment_summary"),
]

for pg_table, ch_table in MARTS:
    pg_count = pg_scalar(f"SELECT COUNT(*) FROM {pg_table}")
    ch_count = ch_scalar(f"SELECT count(*) FROM {ch_table}")
    checks.append((
        f"{pg_table} row count == {ch_table} row count",
        pg_count == ch_count,
        f"pg={pg_count}, ch={ch_count}"
    ))

# -----------------------------
# Print results table
# -----------------------------
print("\n" + "=" * 80)
print("PIPELINE RECONCILIATION REPORT")
print("=" * 80)

for name, ok, detail in checks:
    status = "✓ PASS" if ok else "✗ FAIL"
    print(f"{status}  {name}")
    print(f"        {detail}")

print("=" * 80)

failed = [name for name, ok, _ in checks if not ok]

if failed:
    print(f"\n{len(failed)} check(s) FAILED:")
    for name in failed:
        print(f"  - {name}")
    sys.exit(1)
else:
    print(f"\nAll {len(checks)} checks passed ✓")
    sys.exit(0)
