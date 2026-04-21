-- ==============================================
-- STAGING : stg_complaints
-- Nettoyage table complaints originale
-- ==============================================

SELECT
    complaint_id,
    customer_id,
    CAST(opened_date AS DATE)       AS opened_date,
    CAST(closed_date AS DATE)       AS closed_date,
    category,
    severity,
    status,
    root_cause,
    compensation_xof,
    free_text,
    CASE
        WHEN closed_date IS NULL THEN TRUE
        ELSE FALSE
    END AS is_open,
    CASE
        WHEN closed_date IS NOT NULL
        THEN DATEDIFF('day', opened_date, closed_date)
        ELSE NULL
    END AS resolution_days
FROM {{ source('databank_ci', 'complaints') }}
