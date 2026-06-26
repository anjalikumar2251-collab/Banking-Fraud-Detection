# Credit Card Fraud Detection: SQL Analysis with AI Concepts

## Project Overview

This project analyzes credit card fraud transactions using SQL and explains how fraud detection connects to AI/ML concepts.

My current core skill is SQL, so this project is built as a SQL-first data analysis project. The AI part is included as a learning extension: it explains class imbalance, risk scoring, precision, recall, false positives, false negatives, and threshold trade-offs.

This is not presented as a production machine learning model.

## Business Problem

Credit card fraud is rare, but it is financially important. A company needs to identify suspicious transactions while avoiding too many false alarms for legitimate customers.

The main business questions are:

1. What percentage of transactions are fraudulent?
2. How does transaction amount differ between fraud and legitimate transactions?
3. Are there transaction segments with higher fraud rates?
4. Why is accuracy misleading for fraud detection?
5. How can SQL be used to evaluate AI-style fraud risk scores?

## Dataset

Dataset: Kaggle Credit Card Fraud Detection dataset

```text
Rows: 284,807
Columns: 31
Fraud transactions: 492
Legitimate transactions: 284,315
Fraud rate: 0.1727%
```

Target column:

```text
Class = 0 means legitimate transaction
Class = 1 means fraud transaction
```

The `V1` to `V28` columns are anonymized PCA-transformed features. Because the original feature names are hidden, this project does not assign business meaning to those columns.

## Tools Used

- SQL
- SQLite
- DB Browser for SQLite
- GitHub
- AI/ML concepts for interpretation

## Project Structure

```text
credit-card-fraud-detection-sql-ai/
│
├── data/
│   ├── raw/
│   │   └── creditcard.csv
│   └── processed/
│       └── fraud_detection.db
│
├── docs/
│   └── interview_justification.md
│
├── reports/
│   └── fraud_insights_report.md
│
├── sql/
│   ├── 00_create_table.sql
│   ├── 01_data_quality_checks.sql
│   ├── 02_fraud_analysis.sql
│   ├── 03_risk_segments.sql
│   └── 04_ai_model_evaluation_concepts.sql
│
└── README.md
```

## SQL Analysis Performed

- Data quality checks
- Missing value validation
- Duplicate transaction check
- Overall fraud rate analysis
- Fraud rate by transaction amount band
- Fraud rate by elapsed time segment
- Analysis of anonymized fraud-related features
- Rule-based fraud risk segmentation
- AI-style model evaluation using SQL

## Key Findings

- Only `0.1727%` of transactions are fraud, which makes this a highly imbalanced dataset.
- Fraud transactions had a higher average amount than legitimate transactions.
- Some amount bands had noticeably higher fraud rates, especially zero-amount and larger transactions.
- Late-night elapsed time segments showed a higher fraud rate than other broad time segments.
- Selected anonymized features such as `V14`, `V17`, `V12`, and `V10` showed clear differences between fraud and legitimate transactions.
- A simple SQL risk scoring example showed that accuracy alone is not enough for fraud detection.

## AI/ML Concepts Demonstrated

This project demonstrates AI awareness through:

- Class imbalance
- Fraud risk scoring
- Threshold selection
- Precision
- Recall
- False positives
- False negatives
- Confusion matrix
- Model monitoring from a SQL analyst perspective

The AI section is intentionally explained as an analyst learning extension, not as a claim that I trained a production ML model.

## How To Run

1. Keep the dataset at:

```text
data/raw/creditcard.csv
```

2. Create the SQLite database:

```text
sqlite3 data/processed/fraud_detection.db
```

3. Inside SQLite, run:

```sql
.read sql/00_create_table.sql
.mode csv
.import --skip 1 data/raw/creditcard.csv creditcard
```

4. Run the analysis scripts in order:

```sql
.read sql/01_data_quality_checks.sql
.read sql/02_fraud_analysis.sql
.read sql/03_risk_segments.sql
.read sql/04_ai_model_evaluation_concepts.sql
```

## Project Summary

> This project demonstrates how SQL can be used to analyze credit card transaction data, identify fraud patterns, and support fraud detection workflows. Rather than building a machine learning model, the focus was on exploratory data analysis, data quality validation, fraud risk segmentation, and understanding model evaluation metrics such as precision, recall, false positives, false negatives, and threshold trade-offs from a business analyst's perspective

## Project Highlights

- Analyzed 284K credit card transactions using SQL to identify fraud patterns in a highly imbalanced dataset with a `0.1727%` fraud rate.
- Built SQL-based fraud risk segments and evaluated business trade-offs using precision, recall, false positives, and false negatives.
- Documented how SQL analysts can support AI fraud detection teams through data validation, risk monitoring, and model evaluation.
