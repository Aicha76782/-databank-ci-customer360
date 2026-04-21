-- =================================================================
-- DATABANK CI — COUCHE SÉMANTIQUE COMPLÈTE (VERSION CORRIGÉE)
-- Semantic Layer : Mapping langage métier → modèle physique
-- Auteur  : Analytics Engineer Candidate
-- Date    : Avril 2026
-- Outil   : DuckDB
-- =================================================================

-- SECTION 1 : ENTITÉS MÉTIER
-- -----------------------------------------------------------------

-- 1.1 CLIENT ACTIF
CREATE OR REPLACE VIEW sem_active_customers AS
SELECT
    t.customer_id,
    MAX(t.txn_datetime) AS last_txn_date,
    COUNT(*)            AS txn_count_30d
FROM transactions t
WHERE t.txn_datetime >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY t.customer_id;

-- 1.2 CLIENT DIGITALEMENT ENGAGÉ
CREATE OR REPLACE VIEW sem_digitally_engaged AS
SELECT
    customer_id,
    mobile_app_active,
    internet_banking_active,
    mobile_money_linked,
    CASE
        WHEN mobile_app_active = TRUE AND internet_banking_active = TRUE THEN 'Fully Digital'
        WHEN mobile_app_active = TRUE OR  internet_banking_active = TRUE THEN 'Partially Digital'
        ELSE 'Non Digital'
    END AS digital_status
FROM customers;

-- 1.3 CLIENT HAUTE VALEUR
CREATE OR REPLACE VIEW sem_high_value_customers AS
SELECT
    c.customer_id,
    c.monthly_income_xof,
    COALESCE(SUM(a.avg_balance_90d_xof), 0) AS total_balance_90d,
    CASE
        WHEN COALESCE(SUM(a.avg_balance_90d_xof), 0) > 2000000
          OR c.monthly_income_xof > 400000 THEN TRUE
        ELSE FALSE
    END AS is_high_value
FROM customers c
LEFT JOIN accounts a ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.monthly_income_xof;

-- 1.4 CLIENT À RISQUE
CREATE OR REPLACE VIEW sem_at_risk_customers AS
SELECT
    cs.customer_id,
    cs.churn_risk_score,
    cs.days_since_last_txn,
    cs.complaint_count,
    CASE
        WHEN cs.churn_risk_score > 60    THEN 'Churn Risk Score'
        WHEN cs.days_since_last_txn > 60 THEN 'Inactivity'
        WHEN cs.complaint_count >= 2     THEN 'Complaint Intensity'
        ELSE NULL
    END AS risk_driver
FROM customer_scores cs
WHERE cs.churn_risk_score > 60
   OR cs.days_since_last_txn > 60
   OR cs.complaint_count >= 2;

-- 1.5 CLIENT ÉLIGIBLE CROSS-SELL
CREATE OR REPLACE VIEW sem_crosssell_eligible AS
SELECT
    customer_id,
    crosssell_score,
    engagement_score,
    next_best_offer,
    has_loan,
    has_card
FROM customer_scores
WHERE crosssell_score > 70
  AND engagement_score > 60;

-- 1.6 CLIENT SALARY DIGITALEMENT DORMANT
CREATE OR REPLACE VIEW sem_digitally_dormant_salary AS
SELECT DISTINCT
    c.customer_id,
    c.full_name,
    c.monthly_income_xof,
    c.preferred_channel
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
WHERE a.salary_domiciled_flag = TRUE
  AND c.mobile_app_active = FALSE
  AND c.internet_banking_active = FALSE;

-- SECTION 2 : KPIs
-- -----------------------------------------------------------------

-- 2.1 TAUX DE CLIENTS ACTIFS
CREATE OR REPLACE VIEW kpi_active_rate AS
SELECT
    COUNT(DISTINCT sa.customer_id) AS nb_active_clients,
    COUNT(DISTINCT c.customer_id)  AS nb_total_clients,
    ROUND(COUNT(DISTINCT sa.customer_id) * 100.0
          / COUNT(DISTINCT c.customer_id), 1) AS active_rate_pct
FROM customers c
LEFT JOIN sem_active_customers sa ON c.customer_id = sa.customer_id;

-- 2.2 PRODUITS MOYENS PAR CLIENT
CREATE OR REPLACE VIEW kpi_products_per_customer AS
SELECT
    ROUND(AVG(total_products), 2) AS avg_products_per_customer,
    MIN(total_products)           AS min_products,
    MAX(total_products)           AS max_products
FROM customer_scores;

-- 2.3 BALANCE DEPTH
CREATE OR REPLACE VIEW kpi_balance_depth AS
SELECT
    value_segment,
    COUNT(*)                       AS nb_clients,
    ROUND(AVG(avg_balance_xof), 0) AS avg_balance_xof,
    ROUND(SUM(avg_balance_xof), 0) AS total_balance_xof
FROM customer_scores
GROUP BY value_segment
ORDER BY avg_balance_xof DESC;

-- 2.4 TAUX ADOPTION DIGITALE
CREATE OR REPLACE VIEW kpi_digital_adoption AS
SELECT
    COUNT(CASE WHEN is_digital = TRUE THEN 1 END) AS nb_digital,
    COUNT(*)                                       AS nb_total,
    ROUND(COUNT(CASE WHEN is_digital = TRUE THEN 1 END)
          * 100.0 / COUNT(*), 1)                  AS digital_rate_pct
FROM customer_scores;

-- 2.5 COMPLAINT INTENSITY
CREATE OR REPLACE VIEW kpi_complaint_intensity AS
SELECT
    ROUND(AVG(complaint_count), 2)                  AS avg_complaints_per_client,
    COUNT(CASE WHEN complaint_count > 0 THEN 1 END) AS clients_with_complaints,
    MAX(complaint_count)                             AS max_complaints
FROM customer_scores;

-- 2.6 TAUX CONVERSION OFFRES
CREATE OR REPLACE VIEW kpi_offer_conversion AS
SELECT
    COUNT(*)                                         AS total_offers,
    COUNT(CASE WHEN accepted_flag = TRUE THEN 1 END) AS accepted_offers,
    ROUND(COUNT(CASE WHEN accepted_flag = TRUE THEN 1 END)
          * 100.0 / COUNT(*), 1)                    AS conversion_rate_pct,
    ROUND(AVG(expected_value_xof), 0)                AS avg_offer_value_xof
FROM offers;

-- 2.7 DELINQUENCY FLAGS
CREATE OR REPLACE VIEW kpi_delinquency AS
SELECT
    COUNT(CASE WHEN days_past_due > 0  THEN 1 END) AS clients_delinquent,
    COUNT(CASE WHEN days_past_due > 30 THEN 1 END) AS clients_30dpd,
    COUNT(CASE WHEN days_past_due > 90 THEN 1 END) AS clients_90dpd,
    COUNT(*)                                        AS total_loan_clients
FROM loans;

-- SECTION 3 : ONTOLOGIE
-- -----------------------------------------------------------------

-- 3.1 HIGH-VALUE AT-RISK CUSTOMER
CREATE OR REPLACE VIEW ont_high_value_at_risk AS
SELECT
    c.customer_id,
    c.full_name,
    c.city,
    cs.churn_risk_score,
    cs.avg_balance_xof,
    cs.engagement_score,
    cs.complaint_count,
    cp.churn_probability,
    cp.top_reason,
    cp.recommended_action,
    'High-Value At-Risk' AS business_class
FROM customers c
JOIN customer_scores cs   ON c.customer_id = cs.customer_id
JOIN churn_predictions cp  ON c.customer_id = cp.customer_id
WHERE cs.value_segment = 'High Value'
  AND cs.churn_risk_score > 60
ORDER BY cs.churn_risk_score DESC;

-- 3.2 DIGITALLY DORMANT SALARY CUSTOMER
CREATE OR REPLACE VIEW ont_digitally_dormant_salary AS
SELECT DISTINCT
    c.customer_id,
    c.full_name,
    c.monthly_income_xof,
    c.preferred_channel,
    cs.avg_balance_xof,
    cs.engagement_score,
    cs.crosssell_score,
    'Digitally Dormant Salary Customer' AS business_class
FROM customers c
JOIN customer_scores cs ON c.customer_id = cs.customer_id
JOIN accounts a         ON c.customer_id = a.customer_id
WHERE a.salary_domiciled_flag = TRUE
  AND c.mobile_app_active = FALSE
  AND c.internet_banking_active = FALSE;

-- 3.3 COMPLAINTS-DRIVEN CHURN RISK
CREATE OR REPLACE VIEW ont_complaints_churn_risk AS
SELECT
    c.customer_id,
    c.full_name,
    cs.complaint_count,
    cs.churn_risk_score,
    cs.engagement_score,
    cs.value_segment,
    cp.top_reason,
    'Complaints-Driven Churn Risk' AS business_class
FROM customers c
JOIN customer_scores cs   ON c.customer_id = cs.customer_id
JOIN churn_predictions cp  ON c.customer_id = cp.customer_id
WHERE cs.complaint_count >= 2
  AND cs.churn_risk_score > 50
ORDER BY cs.complaint_count DESC, cs.churn_risk_score DESC;

-- 3.4 CROSS-SELL ELIGIBLE
CREATE OR REPLACE VIEW ont_crosssell_eligible AS
SELECT
    c.customer_id,
    c.full_name,
    c.segment,
    cs.crosssell_score,
    cs.engagement_score,
    cs.next_best_offer,
    cs.has_loan,
    cs.has_card,
    o.expected_value_xof AS pipeline_value_xof,
    'Cross-Sell Eligible' AS business_class
FROM customers c
JOIN customer_scores cs ON c.customer_id = cs.customer_id
LEFT JOIN (
    SELECT customer_id, MAX(expected_value_xof) AS expected_value_xof
    FROM offers WHERE accepted_flag = FALSE
    GROUP BY customer_id
) o ON c.customer_id = o.customer_id
WHERE cs.crosssell_score > 70
  AND cs.engagement_score > 60
ORDER BY cs.crosssell_score DESC;

-- SECTION 4 : CONVENTIONS DE NOMMAGE
-- -----------------------------------------------------------------
-- Préfixes :
--   sem_  → vues sémantiques (entités métier)
--   kpi_  → métriques calculées
--   ont_  → classes ontologiques inférées
--   vw_   → vues de données enrichies
--   fact_ → tables de faits
--   dim_  → dimensions
-- Suffixes :
--   _xof  → montants en Francs CFA
--   _pct  → pourcentages
--   _flag → booléens
--   _id   → identifiants
--   _score → scores 0-100
-- =================================================================
