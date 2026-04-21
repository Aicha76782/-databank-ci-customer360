-- ==============================================
-- MART : mart_customer_360
-- Vue centrale Customer 360
-- Table finale pour Power BI
-- ==============================================

SELECT
    -- IDENTITÉ CLIENT
    c.customer_id,
    c.full_name,
    c.gender,
    c.city,
    c.district,
    c.segment,
    c.occupation,
    c.monthly_income_xof,
    c.onboarding_date,
    c.preferred_channel,
    c.kyc_level,
    c.risk_band,
    c.marital_status,

    -- DIGITAL
    c.mobile_app_active,
    c.internet_banking_active,
    c.mobile_money_linked,

    -- SCORES
    cs.engagement_score,
    cs.churn_risk_score,
    cs.crosssell_score,
    cs.value_segment,
    cs.business_class,
    cs.next_best_offer,
    cs.risk_category,
    cs.engagement_category,

    -- ACTIVITÉ
    cs.days_since_last_txn,
    cs.total_products,
    cs.has_loan,
    cs.has_card,
    cs.is_digital,
    cs.complaint_count,
    cs.txn_count_12m,

    -- BALANCE
    cs.avg_balance_xof,

    -- COMPTES
    acc.nb_accounts,
    acc.total_current_balance_xof,
    acc.has_salary_domiciliation,

    -- FLAGS MÉTIER
    CASE WHEN cs.churn_risk_score > 60
         THEN TRUE ELSE FALSE
    END AS is_at_risk,

    CASE WHEN cs.value_segment = 'High Value'
         THEN TRUE ELSE FALSE
    END AS is_high_value,

    CASE WHEN cs.crosssell_score > 70
         THEN TRUE ELSE FALSE
    END AS is_crosssell_eligible,

    CASE WHEN cs.days_since_last_txn <= 30
         THEN TRUE ELSE FALSE
    END AS is_active

FROM {{ ref('stg_customers') }} c
LEFT JOIN {{ ref('stg_customer_scores') }} cs
       ON c.customer_id = cs.customer_id
LEFT JOIN (
    SELECT
        customer_id,
        COUNT(*)                        AS nb_accounts,
        SUM(current_balance_xof)        AS total_current_balance_xof,
        MAX(salary_domiciled_flag)      AS has_salary_domiciliation
    FROM {{ ref('stg_accounts') }}
    GROUP BY customer_id
) acc ON c.customer_id = acc.customer_id