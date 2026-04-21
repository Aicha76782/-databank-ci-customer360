-- ==============================================
-- STAGING : stg_interactions
-- Nettoyage table interactions originale
-- ==============================================

SELECT
    interaction_id,
    customer_id,
    CAST(interaction_datetime AS TIMESTAMP) AS interaction_datetime,
    channel,
    interaction_type,
    topic,
    sentiment,
    resolved_flag,
    resolution_time_hours,
    agent_team,
    notes,
    CASE
        WHEN sentiment = 'Positive' THEN 1
        WHEN sentiment = 'Neutral'  THEN 0
        ELSE -1
    END AS sentiment_score
FROM {{ source('databank_ci', 'interactions') }}