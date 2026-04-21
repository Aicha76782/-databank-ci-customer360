-- ==============================================
-- MART : mart_transactions_summary
-- Résumé transactions par client
-- Pour page Engagement Power BI
-- ==============================================

SELECT
    customer_id,
    COUNT(*)                        AS total_transactions,
    SUM(amount_xof)                 AS total_amount_xof,
    AVG(amount_xof)                 AS avg_amount_xof,
    MAX(txn_datetime)               AS last_txn_date,
    MIN(txn_datetime)               AS first_txn_date,
    COUNT(DISTINCT txn_month)       AS active_months,
    COUNT(DISTINCT channel_id)      AS channels_used,
    SUM(CASE WHEN direction = 'IN'
        THEN amount_xof ELSE 0 END) AS total_in_xof,
    SUM(CASE WHEN direction = 'OUT'
        THEN amount_xof ELSE 0 END) AS total_out_xof,
    COUNT(CASE WHEN is_disputed = TRUE
        THEN 1 END)                 AS disputed_txns,
    COUNT(CASE WHEN is_international = TRUE
        THEN 1 END)                 AS international_txns
FROM {{ ref('stg_transactions') }}
GROUP BY customer_id