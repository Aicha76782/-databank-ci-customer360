-- ==============================================
-- MART : mart_risk_signals
-- Signaux de risque et rétention par client
-- Pour page Risque Power BI
-- ==============================================

SELECT
    c.customer_id,
    c.full_name,
    c.city,
    c.value_segment,
    c.business_class,

    -- SCORES RISQUE
    c.churn_risk_score,
    c.engagement_score,
    c.risk_category,
    c.is_at_risk,
    c.is_high_value,
    c.days_since_last_txn,

    -- RÉCLAMATIONS
    c.complaint_count,
    comp.open_complaints,
    comp.high_severity_complaints,
    comp.last_complaint_date,

    -- DÉLINQUANCE
    l.has_delinquent_loan,
    l.max_days_past_due,
    l.delinquency_bucket,

    -- INTERACTIONS
    i.negative_interactions,
    i.last_interaction_date,
    i.unresolved_interactions,

    -- ALERTE FINALE
    CASE
        WHEN c.churn_risk_score > 60
         AND c.value_segment = 'High Value' THEN '🔴 URGENT'
        WHEN c.churn_risk_score > 60        THEN '🟠 HIGH'
        WHEN c.churn_risk_score > 40        THEN '🟡 MEDIUM'
        ELSE '🟢 LOW'
    END AS alert_level

FROM {{ ref('mart_customer_360') }} c

LEFT JOIN (
    SELECT
        customer_id,
        COUNT(CASE WHEN is_open = TRUE
              THEN 1 END)              AS open_complaints,
        COUNT(CASE WHEN severity = 'High'
              THEN 1 END)              AS high_severity_complaints,
        MAX(opened_date)               AS last_complaint_date
    FROM {{ ref('stg_complaints') }}
    GROUP BY customer_id
) comp ON c.customer_id = comp.customer_id

LEFT JOIN (
    SELECT
        customer_id,
        MAX(CASE WHEN days_past_due > 0
            THEN TRUE ELSE FALSE END)  AS has_delinquent_loan,
        MAX(days_past_due)             AS max_days_past_due,
        MAX(delinquency_bucket)        AS delinquency_bucket
    FROM {{ ref('stg_loans') }}
    GROUP BY customer_id
) l ON c.customer_id = l.customer_id

LEFT JOIN (
    SELECT
        customer_id,
        COUNT(CASE WHEN sentiment_score = -1
              THEN 1 END)              AS negative_interactions,
        MAX(interaction_datetime)      AS last_interaction_date,
        COUNT(CASE WHEN resolved_flag = FALSE
              THEN 1 END)              AS unresolved_interactions
    FROM {{ ref('stg_interactions') }}
    GROUP BY customer_id
) i ON c.customer_id = i.customer_id