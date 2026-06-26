# Fraud Insights Report

## Executive Summary

This project analyzes 284,807 credit card transactions to identify fraud patterns and explain how SQL analysts can support AI-based fraud detection systems.

The dataset is highly imbalanced. Only 492 transactions are fraud, which means the fraud rate is just 0.1727%. Because of this, accuracy is not a reliable success metric by itself.

## Dataset Summary

| Metric | Value |
|---|---:|
| Total transactions | 284,807 |
| Legitimate transactions | 284,315 |
| Fraud transactions | 492 |
| Fraud rate | 0.1727% |
| Average legitimate amount | 88.29 |
| Average fraud amount | 122.21 |
| Maximum legitimate amount | 25,691.16 |
| Maximum fraud amount | 2,125.87 |

## Key Findings

### 1. Fraud Is Rare

Fraud transactions represent only 0.1727% of the dataset. This creates a class imbalance problem.

Business meaning:

An AI model can appear accurate while still missing many fraud cases. For this reason, fraud detection should be evaluated using recall, precision, false positives, and false negatives.

### 2. Fraud Amounts Are Different

The average fraud transaction amount is 122.21, compared with 88.29 for legitimate transactions.

This does not mean high amount alone proves fraud, but amount can be useful as one signal in a broader risk strategy.

### 3. Some Amount Bands Have Higher Fraud Rates

| Amount band | Transactions | Fraud transactions | Fraud rate |
|---|---:|---:|---:|
| Zero amount | 1,825 | 27 | 1.4795% |
| 0.01 to 10 | 98,439 | 222 | 0.2255% |
| 10.01 to 50 | 90,781 | 57 | 0.0628% |
| 50.01 to 100 | 37,254 | 56 | 0.1503% |
| 100.01 to 500 | 47,366 | 95 | 0.2006% |
| 500.01 to 1000 | 6,202 | 26 | 0.4192% |
| Above 1000 | 2,940 | 9 | 0.3061% |

Business meaning:

The highest fraud rate appears in zero-amount transactions, followed by larger amount bands. Fraud detection should not use amount alone, but amount bands are useful for monitoring.

### 4. Time Segments Show Different Fraud Rates

| Time segment | Transactions | Fraud transactions | Fraud rate |
|---|---:|---:|---:|
| Late night | 23,934 | 124 | 0.5181% |
| Morning | 70,912 | 118 | 0.1664% |
| Afternoon | 96,435 | 134 | 0.1390% |
| Evening | 93,526 | 116 | 0.1240% |

Note: The dataset time column is elapsed seconds from the first transaction, not an actual timestamp.

Business meaning:

Time-based monitoring can help identify unusual fraud concentration, but the anonymized dataset limits deeper customer behavior interpretation.

### 5. Anonymized Features Separate Fraud From Legitimate Transactions

The `V1` to `V28` columns are anonymized PCA features. We cannot give them business names, but we can compare their values between fraud and legitimate transactions.

| Feature | Fraud average | Legitimate average | Difference |
|---|---:|---:|---:|
| V14 | -6.9717 | 0.0121 | -6.9838 |
| V17 | -6.6658 | 0.0115 | -6.6774 |
| V12 | -6.2594 | 0.0108 | -6.2702 |
| V10 | -5.6769 | 0.0098 | -5.6867 |

Business meaning:

These features show strong separation between fraud and legitimate transactions. In a real AI model, such features may be important predictors, but they should not be interpreted as customer attributes because they are anonymized.

## SQL Risk Segmentation

A transparent SQL rule-based risk segment was created using transaction amount and selected anonymized features.

| Risk segment | Transactions | Fraud transactions | Fraud rate |
|---|---:|---:|---:|
| High risk signal | 616 | 399 | 64.7727% |
| Medium risk signal | 2,741 | 18 | 0.6567% |
| Low risk signal | 46,411 | 37 | 0.0797% |
| No risk signal | 235,039 | 38 | 0.0162% |

Business meaning:

The high-risk segment captures a much higher concentration of fraud. This is useful for explaining how fraud teams can prioritize manual review.

## AI Evaluation Learning Section

The project includes a SQL-based scoring example to demonstrate AI model evaluation concepts. This is not a trained ML model. It is a learning tool to understand how risk scores are evaluated.

At a 0.50 threshold:

| Metric | Value |
|---|---:|
| True positives | 410 |
| False positives | 684 |
| True negatives | 283,631 |
| False negatives | 82 |
| Accuracy | 99.73% |
| Precision | 37.48% |
| Recall | 83.33% |
| F1 score | 51.70% |

Business meaning:

Accuracy is very high, but the system still misses 82 fraud transactions. This proves why accuracy alone is not enough for fraud detection.

## Threshold Trade-Off

| Threshold | True positives | False positives | False negatives | Precision | Recall |
|---|---:|---:|---:|---:|---:|
| 0.20 | 440 | 22,327 | 52 | 1.93% | 89.43% |
| 0.30 | 433 | 8,539 | 59 | 4.83% | 88.01% |
| 0.40 | 413 | 1,151 | 79 | 26.41% | 83.94% |
| 0.50 | 410 | 684 | 82 | 37.48% | 83.33% |
| 0.60 | 397 | 160 | 95 | 71.27% | 80.69% |
| 0.70 | 391 | 90 | 101 | 81.29% | 79.47% |

Business meaning:

Lower thresholds catch more fraud but create more false alarms. Higher thresholds reduce false alarms but miss more fraud. The best threshold depends on business cost, manual review capacity, and customer experience.

## Business Recommendations

1. Do not evaluate fraud detection using accuracy alone.
2. Track recall and false negatives because missed fraud can be expensive.
3. Track precision and false positives because too many alerts increase review workload.
4. Use high-risk segments to prioritize manual transaction review.
5. Monitor amount bands and time segments for fraud concentration.
6. Treat anonymized features carefully and avoid assigning business meaning to them.
7. If an AI model is later used, SQL analysts should monitor model outputs, threshold performance, and drift over time.

## Final Conclusion

This project shows SQL analysis, business thinking, and AI readiness. It does not claim deep machine learning expertise. Instead, it shows how a SQL analyst can understand fraud patterns and support AI fraud detection work through data validation, risk segmentation, and model evaluation.
