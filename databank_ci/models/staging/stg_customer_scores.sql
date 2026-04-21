-- ==============================================
-- STAGING : stg_customer_scores
-- Scores enrichis calculés
-- ==============================================

SELECT
    customer_id,
    engagement_score,
    churn_risk_score,
    crosssell_score,
    value_segment,
    business_class,
    next_best_offer,
    days_since_last_txn,
    total_products,
    has_loan,
    has_card,
    is_digital,
    complaint_count,
    txn_count_12m,
    avg_balance_xof,
    monthly_income_xof,
    CASE
        WHEN churn_risk_score > 60  THEN 'High Risk'
        WHEN churn_risk_score > 40  THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS risk_category,
    CASE
        WHEN engagement_score > 75 THEN 'Highly Engaged'
        WHEN engagement_score > 50 THEN 'Engaged'
        ELSE 'Low Engagement'
    END AS engagement_category
FROM {{ source('databank_ci', 'customer_scores') }}