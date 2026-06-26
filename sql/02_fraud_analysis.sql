-- Step 02: Fraud analysis
-- Goal: Understand fraud frequency, transaction amount behavior, and timing patterns.

-- 1. Overall fraud rate
SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN "Class" = 1 THEN 1 ELSE 0 END) AS fraud_transactions,
    SUM(CASE WHEN "Class" = 0 THEN 1 ELSE 0 END) AS legitimate_transactions,
    ROUND(100.0 * SUM(CASE WHEN "Class" = 1 THEN 1 ELSE 0 END) / COUNT(*), 4) AS fraud_rate_percentage
FROM creditcard;

-- 2. Amount summary by transaction type
SELECT
    CASE
        WHEN "Class" = 1 THEN 'Fraud'
        ELSE 'Legitimate'
    END AS transaction_type,
    COUNT(*) AS transactions,
    ROUND(AVG(Amount), 2) AS avg_amount,
    ROUND(MIN(Amount), 2) AS min_amount,
    ROUND(MAX(Amount), 2) AS max_amount,
    ROUND(SUM(Amount), 2) AS total_amount
FROM creditcard
GROUP BY "Class"
ORDER BY "Class";

-- 3. Fraud rate by amount band
WITH amount_bands AS (
    SELECT
        CASE
            WHEN Amount = 0 THEN '00: Zero amount'
            WHEN Amount > 0 AND Amount <= 10 THEN '01: 0.01 to 10'
            WHEN Amount > 10 AND Amount <= 50 THEN '02: 10.01 to 50'
            WHEN Amount > 50 AND Amount <= 100 THEN '03: 50.01 to 100'
            WHEN Amount > 100 AND Amount <= 500 THEN '04: 100.01 to 500'
            WHEN Amount > 500 AND Amount <= 1000 THEN '05: 500.01 to 1000'
            ELSE '06: Above 1000'
        END AS amount_band,
        "Class"
    FROM creditcard
)
SELECT
    amount_band,
    COUNT(*) AS transactions,
    SUM(CASE WHEN "Class" = 1 THEN 1 ELSE 0 END) AS fraud_transactions,
    ROUND(100.0 * SUM(CASE WHEN "Class" = 1 THEN 1 ELSE 0 END) / COUNT(*), 4) AS fraud_rate_percentage
FROM amount_bands
GROUP BY amount_band
ORDER BY amount_band;

-- 4. Fraud rate by elapsed hour
-- Time is not a real clock timestamp. It is seconds elapsed from the first transaction.
WITH hourly AS (
    SELECT
        CAST(("Time" / 3600) AS INTEGER) % 24 AS elapsed_hour,
        "Class"
    FROM creditcard
)
SELECT
    elapsed_hour,
    COUNT(*) AS transactions,
    SUM(CASE WHEN "Class" = 1 THEN 1 ELSE 0 END) AS fraud_transactions,
    ROUND(100.0 * SUM(CASE WHEN "Class" = 1 THEN 1 ELSE 0 END) / COUNT(*), 4) AS fraud_rate_percentage
FROM hourly
GROUP BY elapsed_hour
ORDER BY elapsed_hour;

-- 5. Fraud rate by broad time segment
WITH time_segments AS (
    SELECT
        CASE
            WHEN (CAST(("Time" / 3600) AS INTEGER) % 24) BETWEEN 0 AND 5 THEN 'Late night'
            WHEN (CAST(("Time" / 3600) AS INTEGER) % 24) BETWEEN 6 AND 11 THEN 'Morning'
            WHEN (CAST(("Time" / 3600) AS INTEGER) % 24) BETWEEN 12 AND 17 THEN 'Afternoon'
            ELSE 'Evening'
        END AS time_segment,
        "Class"
    FROM creditcard
)
SELECT
    time_segment,
    COUNT(*) AS transactions,
    SUM(CASE WHEN "Class" = 1 THEN 1 ELSE 0 END) AS fraud_transactions,
    ROUND(100.0 * SUM(CASE WHEN "Class" = 1 THEN 1 ELSE 0 END) / COUNT(*), 4) AS fraud_rate_percentage
FROM time_segments
GROUP BY time_segment
ORDER BY fraud_rate_percentage DESC;

-- 6. Compare selected anonymized features
-- The V columns are PCA-transformed and anonymized, so they should not be given business names.
WITH feature_comparison AS (
    SELECT
        'V14' AS feature_name,
        ROUND(AVG(CASE WHEN "Class" = 1 THEN V14 END), 4) AS fraud_avg,
        ROUND(AVG(CASE WHEN "Class" = 0 THEN V14 END), 4) AS legitimate_avg,
        ROUND(AVG(CASE WHEN "Class" = 1 THEN V14 END) - AVG(CASE WHEN "Class" = 0 THEN V14 END), 4) AS difference
    FROM creditcard
    UNION ALL
    SELECT
        'V12',
        ROUND(AVG(CASE WHEN "Class" = 1 THEN V12 END), 4),
        ROUND(AVG(CASE WHEN "Class" = 0 THEN V12 END), 4),
        ROUND(AVG(CASE WHEN "Class" = 1 THEN V12 END) - AVG(CASE WHEN "Class" = 0 THEN V12 END), 4)
    FROM creditcard
    UNION ALL
    SELECT
        'V10',
        ROUND(AVG(CASE WHEN "Class" = 1 THEN V10 END), 4),
        ROUND(AVG(CASE WHEN "Class" = 0 THEN V10 END), 4),
        ROUND(AVG(CASE WHEN "Class" = 1 THEN V10 END) - AVG(CASE WHEN "Class" = 0 THEN V10 END), 4)
    FROM creditcard
    UNION ALL
    SELECT
        'V17',
        ROUND(AVG(CASE WHEN "Class" = 1 THEN V17 END), 4),
        ROUND(AVG(CASE WHEN "Class" = 0 THEN V17 END), 4),
        ROUND(AVG(CASE WHEN "Class" = 1 THEN V17 END) - AVG(CASE WHEN "Class" = 0 THEN V17 END), 4)
    FROM creditcard
)
SELECT
    feature_name,
    fraud_avg,
    legitimate_avg,
    difference
FROM feature_comparison
ORDER BY ABS(difference) DESC;

-- 7. Largest fraud transactions
SELECT
    "Time",
    Amount,
    V10,
    V12,
    V14,
    V17
FROM creditcard
WHERE "Class" = 1
ORDER BY Amount DESC
LIMIT 20;
