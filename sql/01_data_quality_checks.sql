-- Step 01: Data quality checks
-- Goal: Confirm that the dataset is complete, valid, and ready for analysis.

-- 1. Total transaction count
SELECT
    COUNT(*) AS total_transactions
FROM creditcard;

-- 2. Missing values in business-critical columns
SELECT
    SUM(CASE WHEN "Time" IS NULL THEN 1 ELSE 0 END) AS missing_time,
    SUM(CASE WHEN Amount IS NULL THEN 1 ELSE 0 END) AS missing_amount,
    SUM(CASE WHEN "Class" IS NULL THEN 1 ELSE 0 END) AS missing_class
FROM creditcard;

-- 3. Rows with any missing anonymized feature
SELECT
    SUM(
        CASE
            WHEN V1 IS NULL OR V2 IS NULL OR V3 IS NULL OR V4 IS NULL OR V5 IS NULL
              OR V6 IS NULL OR V7 IS NULL OR V8 IS NULL OR V9 IS NULL OR V10 IS NULL
              OR V11 IS NULL OR V12 IS NULL OR V13 IS NULL OR V14 IS NULL OR V15 IS NULL
              OR V16 IS NULL OR V17 IS NULL OR V18 IS NULL OR V19 IS NULL OR V20 IS NULL
              OR V21 IS NULL OR V22 IS NULL OR V23 IS NULL OR V24 IS NULL OR V25 IS NULL
              OR V26 IS NULL OR V27 IS NULL OR V28 IS NULL
            THEN 1 ELSE 0
        END
    ) AS rows_missing_anonymized_features
FROM creditcard;

-- 4. Validate fraud class values
SELECT
    "Class",
    COUNT(*) AS transactions
FROM creditcard
GROUP BY "Class"
ORDER BY "Class";

-- 5. Class imbalance check
SELECT
    CASE
        WHEN "Class" = 1 THEN 'Fraud'
        ELSE 'Legitimate'
    END AS transaction_type,
    COUNT(*) AS transactions,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 4) AS percentage_of_total
FROM creditcard
GROUP BY "Class"
ORDER BY "Class";

-- 6. Amount range check
SELECT
    ROUND(MIN(Amount), 2) AS min_amount,
    ROUND(AVG(Amount), 2) AS avg_amount,
    ROUND(MAX(Amount), 2) AS max_amount,
    SUM(CASE WHEN Amount < 0 THEN 1 ELSE 0 END) AS negative_amount_rows
FROM creditcard;

-- 7. Time range check
SELECT
    MIN("Time") AS min_elapsed_seconds,
    MAX("Time") AS max_elapsed_seconds,
    ROUND(MAX("Time") / 3600.0, 2) AS max_elapsed_hours
FROM creditcard;

-- 8. Exact duplicate row check
WITH duplicate_groups AS (
    SELECT
        "Time", V1, V2, V3, V4, V5, V6, V7, V8, V9, V10,
        V11, V12, V13, V14, V15, V16, V17, V18, V19, V20,
        V21, V22, V23, V24, V25, V26, V27, V28, Amount, "Class",
        COUNT(*) AS row_count
    FROM creditcard
    GROUP BY
        "Time", V1, V2, V3, V4, V5, V6, V7, V8, V9, V10,
        V11, V12, V13, V14, V15, V16, V17, V18, V19, V20,
        V21, V22, V23, V24, V25, V26, V27, V28, Amount, "Class"
    HAVING COUNT(*) > 1
)
SELECT
    COUNT(*) AS duplicate_groups,
    COALESCE(SUM(row_count - 1), 0) AS duplicate_rows
FROM duplicate_groups;
