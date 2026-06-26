# Data

This project uses the Kaggle Credit Card Fraud Detection dataset.

The raw CSV file is not committed to GitHub because it is large. Keep it locally at:

```text
data/raw/creditcard.csv
```

Expected dataset shape:

```text
Rows: 284,807
Columns: 31
Target column: Class
Class 0: Legitimate transaction
Class 1: Fraud transaction
```

## SQLite Import Option

From the project folder, create a local SQLite database:

```text
sqlite3 data/processed/fraud_detection.db
```

Inside SQLite:

```sql
.read sql/00_create_table.sql
.mode csv
.import --skip 1 data/raw/creditcard.csv creditcard
SELECT COUNT(*) FROM creditcard;
```

The expected row count is `284807`.
