-- ==============================================
-- STAGING : stg_customers
-- Nettoyage table customers originale
-- ==============================================

SELECT
    customer_id,
    full_name,
    gender,
    CAST(date_of_birth AS DATE)     AS date_of_birth,
    city,
    district,
    occupation,
    segment,
    monthly_income_xof,
    CAST(onboarding_date AS DATE)   AS onboarding_date,
    primary_branch_id,
    preferred_channel,
    mobile_app_active,
    internet_banking_active,
    mobile_money_linked,
    kyc_level,
    risk_band,
    marketing_opt_in,
    marital_status
FROM {{ source('databank_ci', 'customers') }}