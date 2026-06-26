-- Step 03: Risk segmentation using SQL
-- Goal: Build analyst-friendly fraud risk segments.
--
-- This is not a machine learning model. It is a transparent SQL rule-based
-- segmentation used to understand how fraud scoring logic can be evaluated.

-- 1. Segment transactions by number of risk signals
WITH risk_flags AS (
    SELECT
        Amount,
        "Class",
        CASE WHEN Amount >= 200 THEN 1 ELSE 0 END AS high_amount_flag,
        CASE WHEN V14 <= -2 THEN 1 ELSE 0 END AS v14_flag,
        CASE WHEN V12 <= -2 THEN 1 ELSE 0 END AS v12_flag,
        CASE WHEN V10 <= -2 THEN 1 ELSE 0 END AS v10_flag,
        CASE WHEN V17 <= -2 THEN 1 ELSE 0 END AS v17_flag
    FROM creditcard
),
scored AS (
    SELECT
        Amount,
        "Class",
        high_amount_flag + v14_flag + v12_flag + v10_flag + v17_flag AS risk_signal_count
    FROM risk_flags
),
segmented AS (
    SELECT
        CASE
            WHEN risk_signal_count >= 3 THEN 'High risk signal'
            WHEN risk_signal_count = 2 THEN 'Medium risk signal'
            WHEN risk_signal_count = 1 THEN 'Low risk signal'
            ELSE 'No risk signal'
        END AS risk_segment,
        Amount,
        "Class"
    FROM scored
)
SELECT
    risk_segment,
    COUNT(*) AS transactions,
    SUM(CASE WHEN "Class" = 1 THEN 1 ELSE 0 END) AS fraud_transactions,
    ROUND(100.0 * SUM(CASE WHEN "Class" = 1 THEN 1 ELSE 0 END) / COUNT(*), 4) AS fraud_rate_percentage,
    ROUND(AVG(Amount), 2) AS avg_amount
FROM segmented
GROUP BY risk_segment
ORDER BY fraud_rate_percentage DESC;

-- 2. Evaluate individual risk signals
WITH signals AS (
    SELECT 'Amount >= 200' AS signal_name, "Class" FROM creditcard WHERE Amount >= 200
    UNION ALL
    SELECT 'V14 <= -2', "Class" FROM creditcard WHERE V14 <= -2
    UNION ALL
    SELECT 'V12 <= -2', "Class" FROM creditcard WHERE V12 <= -2
    UNION ALL
    SELECT 'V10 <= -2', "Class" FROM creditcard WHERE V10 <= -2
    UNION ALL
    SELECT 'V17 <= -2', "Class" FROM creditcard WHERE V17 <= -2
)
SELECT
    signal_name,
    COUNT(*) AS flagged_transactions,
    SUM(CASE WHEN "Class" = 1 THEN 1 ELSE 0 END) AS fraud_transactions,
    ROUND(100.0 * SUM(CASE WHEN "Class" = 1 THEN 1 ELSE 0 END) / COUNT(*), 4) AS fraud_rate_percentage
FROM signals
GROUP BY signal_name
ORDER BY fraud_rate_percentage DESC;

-- 3. Amount bands inside high-risk transactions
WITH risk_flags AS (
    SELECT
        Amount,
        "Class",
        CASE WHEN Amount >= 200 THEN 1 ELSE 0 END
        + CASE WHEN V14 <= -2 THEN 1 ELSE 0 END
        + CASE WHEN V12 <= -2 THEN 1 ELSE 0 END
        + CASE WHEN V10 <= -2 THEN 1 ELSE 0 END
        + CASE WHEN V17 <= -2 THEN 1 ELSE 0 END AS risk_signal_count
    FROM creditcard
),
high_risk AS (
    SELECT
        CASE
            WHEN Amount = 0 THEN '00: Zero amount'
            WHEN Amount > 0 AND Amount <= 10 THEN '01: 0.01 to 10'
            WHEN Amount > 10 AND Amount <= 50 THEN '02: 10.01 to 50'
            WHEN Amount > 50 AND Amount <= 100 THEN '03: 50.01 to 100'
            WHEN Amount > 100 AND Amount <= 500 THEN '04: 100.01 to 500'
            ELSE '05: Above 500'
        END AS amount_band,
        "Class"
    FROM risk_flags
    WHERE risk_signal_count >= 3
)
SELECT
    amount_band,
    COUNT(*) AS high_risk_transactions,
    SUM(CASE WHEN "Class" = 1 THEN 1 ELSE 0 END) AS fraud_transactions,
    ROUND(100.0 * SUM(CASE WHEN "Class" = 1 THEN 1 ELSE 0 END) / COUNT(*), 4) AS fraud_rate_percentage
FROM high_risk
GROUP BY amount_band
ORDER BY amount_band;
