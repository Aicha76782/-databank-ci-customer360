-- ==============================================
-- STAGING : stg_cards
-- Nettoyage table cards originale
-- ==============================================

SELECT
    card_id,
    customer_id,
    account_id,
    card_type,
    card_tier,
    network,
    CAST(issue_date AS DATE)    AS issue_date,
    CAST(expiry_date AS DATE)   AS expiry_date,
    status,
    contactless_flag,
    ecommerce_enabled,
    monthly_spend_90d_xof,
    CASE
        WHEN status = 'Active'
         AND expiry_date > CURRENT_DATE THEN TRUE
        ELSE FALSE
    END AS is_active_valid
FROM {{ source('databank_ci', 'cards') }}