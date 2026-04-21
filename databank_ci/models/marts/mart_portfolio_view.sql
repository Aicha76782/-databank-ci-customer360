-- ==============================================
-- MART : mart_portfolio_view
-- Vue portefeuille global
-- Pour page Portefeuille Power BI
-- ==============================================

SELECT
    -- SEGMENTATION
    c.segment,
    c.value_segment,
    c.city,
    c.preferred_channel,
    c.kyc_level,
    c.risk_band,

    -- COMPTAGES
    COUNT(DISTINCT c.customer_id)   AS nb_clients,

    COUNT(DISTINCT CASE
        WHEN c.is_active = TRUE
        THEN c.customer_id END)     AS nb_active_clients,

    COUNT(DISTINCT CASE
        WHEN c.is_at_risk = TRUE
        THEN c.customer_id END)     AS nb_at_risk_clients,

    COUNT(DISTINCT CASE
        WHEN c.is_digital = TRUE
        THEN c.customer_id END)     AS nb_digital_clients,

    -- BALANCES
    SUM(c.avg_balance_xof)          AS total_balance_xof,
    AVG(c.avg_balance_xof)          AS avg_balance_xof,

    -- PRODUITS
    AVG(c.total_products)           AS avg_products,
    SUM(CASE WHEN c.has_loan = TRUE
        THEN 1 ELSE 0 END)          AS nb_clients_with_loan,
    SUM(CASE WHEN c.has_card = TRUE
        THEN 1 ELSE 0 END)          AS nb_clients_with_card,

    -- REVENUS
    AVG(c.monthly_income_xof)       AS avg_monthly_income_xof,

    -- TAUX
    ROUND(COUNT(DISTINCT CASE
        WHEN c.is_active = TRUE
        THEN c.customer_id END)
        * 100.0 / COUNT(DISTINCT c.customer_id), 1)
                                    AS active_rate_pct,

    ROUND(COUNT(DISTINCT CASE
        WHEN c.is_digital = TRUE
        THEN c.customer_id END)
        * 100.0 / COUNT(DISTINCT c.customer_id), 1)
                                    AS digital_rate_pct

FROM {{ ref('mart_customer_360') }} c
GROUP BY
    c.segment,
    c.value_segment,
    c.city,
    c.preferred_channel,
    c.kyc_level,
    c.risk_band