-- ==============================================
-- MART : mart_crosssell_opportunities
-- Opportunités cross-sell par client
-- Pour page Cross-sell Power BI
-- ==============================================

SELECT
    c.customer_id,
    c.full_name,
    c.city,
    c.segment,
    c.value_segment,
    c.monthly_income_xof,
    c.crosssell_score,
    c.engagement_score,
    c.next_best_offer,
    c.has_loan,
    c.has_card,
    c.is_digital,
    c.is_crosssell_eligible,

    -- OFFRES EXISTANTES
    off.nb_offers_sent,
    off.nb_offers_accepted,
    off.last_offer_date,
    off.total_pipeline_xof,
    off.best_offer_value_xof,

    -- LACUNES PRODUITS
    CASE WHEN c.has_loan = FALSE
        THEN TRUE ELSE FALSE
    END AS missing_loan,

    CASE WHEN c.has_card = FALSE
        THEN TRUE ELSE FALSE
    END AS missing_card,

    CASE WHEN c.is_digital = FALSE
        THEN TRUE ELSE FALSE
    END AS missing_digital,

    -- POTENTIEL VALEUR
    CASE
        WHEN c.monthly_income_xof > 400000 THEN 'Élevé'
        WHEN c.monthly_income_xof > 200000 THEN 'Moyen'
        ELSE 'Faible'
    END AS revenue_potential,

    -- PRIORITÉ ACTION
    CASE
        WHEN c.crosssell_score > 80
         AND c.engagement_score > 70 THEN 'PRIORITÉ 1'
        WHEN c.crosssell_score > 70  THEN 'PRIORITÉ 2'
        WHEN c.crosssell_score > 50  THEN 'PRIORITÉ 3'
        ELSE 'STANDARD'
    END AS action_priority

FROM {{ ref('mart_customer_360') }} c
LEFT JOIN (
    SELECT
        customer_id,
        COUNT(*)                            AS nb_offers_sent,
        SUM(CASE WHEN accepted_flag = TRUE
            THEN 1 ELSE 0 END)             AS nb_offers_accepted,
        MAX(offer_date)                     AS last_offer_date,
        SUM(CASE WHEN accepted_flag = FALSE
            THEN expected_value_xof END)   AS total_pipeline_xof,
        MAX(expected_value_xof)             AS best_offer_value_xof
    FROM {{ ref('stg_offers') }}
    GROUP BY customer_id
) off ON c.customer_id = off.customer_id
WHERE c.is_crosssell_eligible = TRUE
   OR c.crosssell_score > 50