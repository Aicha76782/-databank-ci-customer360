-- ==============================================
-- STAGING : stg_transactions
-- Nettoyage table transactions originale
-- ==============================================

SELECT
    txn_id,
    account_id,
    customer_id,
    CAST(txn_datetime AS TIMESTAMP) AS txn_datetime,
    txn_type,
    channel_id,
    merchant_category,
    amount_xof,
    direction,
    counterparty_type,
    city,
    is_international,
    is_disputed,
    DATE_TRUNC('month', txn_datetime) AS txn_month
FROM {{ source('databank_ci', 'transactions') }}