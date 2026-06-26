-- Step 04: AI model evaluation concepts using SQL
-- Goal: Show AI awareness without pretending this is a trained ML model.
--
-- In real companies, data analysts often evaluate model outputs in SQL.
-- A fraud model usually returns a risk score from 0 to 1. The business then
-- chooses a threshold, such as 0.50, to decide which transactions to review.
--
-- This file creates a simple rule-based score only for learning. It helps
-- explain precision, recall, false positives, and false negatives.

-- 1. Confusion matrix at a 0.50 risk threshold
WITH scored AS (
    SELECT
        "Class" AS actual_class,
        MIN(
            1.0,
            CASE WHEN Amount >= 200 THEN 0.10 ELSE 0 END
            + CASE WHEN V14 <= -2 THEN 0.30 ELSE 0 END
            + CASE WHEN V12 <= -2 THEN 0.20 ELSE 0 END
            + CASE WHEN V10 <= -2 THEN 0.20 ELSE 0 END
            + CASE WHEN V17 <= -2 THEN 0.20 ELSE 0 END
        ) AS fraud_score
    FROM creditcard
),
predictions AS (
    SELECT
        actual_class,
        fraud_score,
        CASE WHEN fraud_score >= 0.50 THEN 1 ELSE 0 END AS predicted_class
    FROM scored
),
confusion_matrix AS (
    SELECT
        SUM(CASE WHEN actual_class = 1 AND predicted_class = 1 THEN 1 ELSE 0 END) AS true_positives,
        SUM(CASE WHEN actual_class = 0 AND predicted_class = 1 THEN 1 ELSE 0 END) AS false_positives,
        SUM(CASE WHEN actual_class = 0 AND predicted_class = 0 THEN 1 ELSE 0 END) AS true_negatives,
        SUM(CASE WHEN actual_class = 1 AND predicted_class = 0 THEN 1 ELSE 0 END) AS false_negatives
    FROM predictions
)
SELECT
    true_positives,
    false_positives,
    true_negatives,
    false_negatives,
    ROUND(100.0 * (true_positives + true_negatives) / (true_positives + false_positives + true_negatives + false_negatives), 2) AS accuracy_percentage,
    ROUND(100.0 * true_positives / NULLIF(true_positives + false_positives, 0), 2) AS precision_percentage,
    ROUND(100.0 * true_positives / NULLIF(true_positives + false_negatives, 0), 2) AS recall_percentage,
    ROUND(100.0 * (2.0 * true_positives) / NULLIF((2.0 * true_positives + false_positives + false_negatives), 0), 2) AS f1_percentage
FROM confusion_matrix;

-- 2. Threshold comparison
-- Lower threshold: catches more fraud, but creates more false alarms.
-- Higher threshold: fewer false alarms, but misses more fraud.
WITH thresholds(threshold) AS (
    VALUES (0.20), (0.30), (0.40), (0.50), (0.60), (0.70)
),
scored AS (
    SELECT
        "Class" AS actual_class,
        MIN(
            1.0,
            CASE WHEN Amount >= 200 THEN 0.10 ELSE 0 END
            + CASE WHEN V14 <= -2 THEN 0.30 ELSE 0 END
            + CASE WHEN V12 <= -2 THEN 0.20 ELSE 0 END
            + CASE WHEN V10 <= -2 THEN 0.20 ELSE 0 END
            + CASE WHEN V17 <= -2 THEN 0.20 ELSE 0 END
        ) AS fraud_score
    FROM creditcard
),
predictions AS (
    SELECT
        t.threshold,
        s.actual_class,
        CASE WHEN s.fraud_score >= t.threshold THEN 1 ELSE 0 END AS predicted_class
    FROM scored s
    CROSS JOIN thresholds t
),
metrics AS (
    SELECT
        threshold,
        SUM(CASE WHEN actual_class = 1 AND predicted_class = 1 THEN 1 ELSE 0 END) AS true_positives,
        SUM(CASE WHEN actual_class = 0 AND predicted_class = 1 THEN 1 ELSE 0 END) AS false_positives,
        SUM(CASE WHEN actual_class = 0 AND predicted_class = 0 THEN 1 ELSE 0 END) AS true_negatives,
        SUM(CASE WHEN actual_class = 1 AND predicted_class = 0 THEN 1 ELSE 0 END) AS false_negatives
    FROM predictions
    GROUP BY threshold
)
SELECT
    threshold,
    true_positives,
    false_positives,
    false_negatives,
    ROUND(100.0 * true_positives / NULLIF(true_positives + false_positives, 0), 2) AS precision_percentage,
    ROUND(100.0 * true_positives / NULLIF(true_positives + false_negatives, 0), 2) AS recall_percentage,
    CASE
        WHEN false_negatives > false_positives THEN 'May miss too many fraud cases'
        WHEN false_positives > false_negatives THEN 'May create many manual reviews'
        ELSE 'Balanced error count'
    END AS business_interpretation
FROM metrics
ORDER BY threshold;
