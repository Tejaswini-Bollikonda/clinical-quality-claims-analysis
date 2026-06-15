"""
Runs clinical_quality_claims_analysis.sql against an in-memory SQLite database
and prints every output table.

Usage:
    python run_analysis.py

Requires only the Python standard library (sqlite3).
"""

import sqlite3
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
SQL_FILE = SCRIPT_DIR / "clinical_quality_claims_analysis.sql"

OUTPUT_TABLES = [
    "data_quality_summary",
    "monthly_quality_summary",
    "provider_quality_summary",
    "diagnosis_quality_summary",
    "improvement_opportunities",
    "readmission_analysis",
    "provider_benchmarking",
    "provider_quality_score_model",
]


def fmt(value):
    if value is None:
        return ""
    if isinstance(value, float):
        if value.is_integer():
            return str(int(value))
        return f"{value:.2f}"
    return str(value)


def print_table(title, columns, rows):
    print(f"\n===== {title}  ({len(rows)} rows) =====")
    str_rows = [[fmt(v) for v in r] for r in rows]
    widths = [len(c) for c in columns]
    for r in str_rows:
        for i, v in enumerate(r):
            widths[i] = max(widths[i], len(v))

    def render(row):
        return " | ".join(v.ljust(widths[i]) for i, v in enumerate(row))

    print(render(columns))
    print("-+-".join("-" * w for w in widths))
    for r in str_rows:
        print(render(r))


def main():
    if not SQL_FILE.exists():
        print(f"SQL file not found: {SQL_FILE}", file=sys.stderr)
        sys.exit(1)

    sql = SQL_FILE.read_text(encoding="utf-8")
    conn = sqlite3.connect(":memory:")
    try:
        conn.executescript(sql)
        for table in OUTPUT_TABLES:
            cur = conn.execute(f"SELECT * FROM {table}")
            columns = [d[0] for d in cur.description]
            rows = cur.fetchall()
            print_table(table, columns, rows)
    finally:
        conn.close()


if __name__ == "__main__":
    main()
