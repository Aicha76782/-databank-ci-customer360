-- ==============================================
-- STAGING : stg_loans
-- Nettoyage table loans originale
-- ==============================================

SELECT
    loan_id,
    customer_id,
    repayment_account_id,
    loan_type,
    CAST(origination_date AS DATE)  AS origination_date,
    principal_xof,
    interest_rate_pct,
    term_months,
    monthly_installment_xof,
    outstanding_balance_xof,
    days_past_due,
    status,
    purpose,
    collateral_flag,
    CAST(next_due_date AS DATE)     AS next_due_date,
    CASE
        WHEN days_past_due = 0  THEN 'Current'
        WHEN days_past_due <= 30 THEN '1-30 DPD'
        WHEN days_past_due <= 90 THEN '31-90 DPD'
        ELSE '90+ DPD'
    END AS delinquency_bucket
FROM {{ source('databank_ci', 'loans') }}