-- ==============================================
-- STAGING : stg_offers
-- Nettoyage table offers originale
-- ==============================================

SELECT
    offer_id,
    customer_id,
    CAST(offer_date AS DATE)    AS offer_date,
    offer_type,
    channel,
    accepted_flag,
    product_target,
    expected_value_xof,
    CASE
        WHEN accepted_flag = TRUE THEN 'Accepted'
        ELSE 'Pending'
    END AS offer_status
FROM {{ source('databank_ci', 'offers') }}