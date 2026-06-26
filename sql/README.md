# SQL Script Order

Run the scripts in this order:

```text
00_create_table.sql
01_data_quality_checks.sql
02_fraud_analysis.sql
03_risk_segments.sql
04_ai_model_evaluation_concepts.sql
```

## What Each Script Does

| Script | Purpose |
|---|---|
| `00_create_table.sql` | Creates the SQLite table structure |
| `01_data_quality_checks.sql` | Checks row count, missing values, class imbalance, amount range, and duplicates |
| `02_fraud_analysis.sql` | Analyzes fraud rate, amount bands, time segments, and anonymized features |
| `03_risk_segments.sql` | Creates SQL-based fraud risk segments |
| `04_ai_model_evaluation_concepts.sql` | Demonstrates AI evaluation concepts using SQL |

The fourth script is a learning extension. It does not train a machine learning model.
