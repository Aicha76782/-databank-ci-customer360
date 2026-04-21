-- ==============================================
-- STAGING : stg_accounts
-- Nettoyage table accounts originale
-- ==============================================

SELECT
    account_id,
    customer_id,
    account_type,
    currency,
    CAST(open_date AS DATE)  AS open_date,
    status,
    branch_id,
    avg_balance_90d_xof,
    current_balance_xof,
    salary_domiciled_flag,
    overdraft_limit_xof
FROM {{ source('databank_ci', 'accounts') }}