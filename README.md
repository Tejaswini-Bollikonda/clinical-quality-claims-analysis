# Clinical Quality and Claims Performance Monitoring — SQL Sample

**Author:** Tejaswini Bollikonda

A self-contained SQL analytical sample that builds an end-to-end healthcare quality and claims monitoring workflow on synthetic data. Demonstrates data quality checks, dimensional joins, KPI roll-ups, readmission analysis, provider benchmarking against network averages, and a weighted quality-review prioritization score.

Written in SQLite dialect — runs anywhere SQLite runs (SQLite CLI, DBeaver, Python's `sqlite3` module, etc.). No external dependencies.

## What it produces

The script creates source tables (`members`, `providers`, `claims`), inserts ~30 synthetic claims across Jan–Apr 2025, then builds eight analytical output tables:

| Table | Purpose |
|---|---|
| `data_quality_summary` | Row counts, distinct keys, null/negative-value checks, totals |
| `monthly_quality_summary` | Monthly KPI roll-up: approval rate, denial rate, readmissions, high-cost claims |
| `provider_quality_summary` | Per-provider rates of denials, readmissions, high-cost claims |
| `diagnosis_quality_summary` | Same KPIs sliced by diagnosis group |
| `improvement_opportunities` | Row-level list of claims flagged for review with a reason code |
| `readmission_analysis` | Readmission rates by age group × claim type × diagnosis × provider type |
| `provider_benchmarking` | Each provider's rates compared to the network-wide average (variance %) |
| `provider_quality_score_model` | Weighted priority score (35% denial + 30% readmission + 20% high-cost + 15% eligibility) with `High` / `Medium` / `Low` priority label |

## How to run

### Option 1 — Python (recommended, zero install)

Python 3 ships with `sqlite3` in the standard library. From this folder:

```powershell
python run_analysis.py
```

Prints all eight output tables as formatted text. Uses an in-memory database — leaves nothing behind on disk.

### Option 2 — SQLite CLI

```powershell
sqlite3 :memory: < clinical_quality_claims_analysis.sql
```

### Option 3 — DBeaver / VS Code SQLTools / any GUI

1. Connect to a new in-memory or file-based SQLite database.
2. Open `clinical_quality_claims_analysis.sql`.
3. Execute the whole script. The final `SELECT * FROM <table>` statements at the bottom (Section 13) display each output.

## Sample insights (from the synthetic data)

- **Top quality-review priority:** Westview Hospital (P005) and Northside Medical Center (P001) — zero denials but 50–60% readmission rates and 80–100% high-cost rates among inpatient cardiology/neurology cases.
- **Distinct quality archetype** at Metro Emergency Care (P004): 60% denial rate paired with 60% eligibility-issue rate — points to an intake/verification breakdown rather than a clinical-outcome problem.
- **Most concentrated cohort:** 65+ inpatient cardiology at hospital-type providers shows a **75% readmission rate** — the natural drill-down target for a care-management intervention.

## File layout

```
clinical-quality-claims-analysis/
├── README.md
├── clinical_quality_claims_analysis.sql   ← the analytical script
├── run_analysis.py                        ← Python runner (uses stdlib sqlite3)
└── .gitignore
```
