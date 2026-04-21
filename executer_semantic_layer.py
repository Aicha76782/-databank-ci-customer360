"""
DATABANK CI — Exécution de la couche sémantique
Ce script exécute chaque vue une par une
pour identifier précisément les erreurs
"""

import duckdb

# ── CONNEXION ──────────────────────────────────────────────────
con = duckdb.connect("databank_ci.duckdb")
print("✅ Connexion DuckDB réussie")
print("=" * 55)

# ── LISTE DES VUES À CRÉER ─────────────────────────────────────
vues = {

    "sem_active_customers": """
        CREATE OR REPLACE VIEW sem_active_customers AS
        SELECT
            t.customer_id,
            MAX(t.txn_datetime) AS last_txn_date,
            COUNT(*)            AS txn_count_30d
        FROM transactions t
        WHERE CAST(t.txn_datetime AS DATE) >= CURRENT_DATE - INTERVAL '30 days'
        GROUP BY t.customer_id
    """,

    "sem_digitally_engaged": """
        CREATE OR REPLACE VIEW sem_digitally_engaged AS
        SELECT
            customer_id,
            mobile_app_active,
            internet_banking_active,
            mobile_money_linked,
            CASE
                WHEN mobile_app_active = TRUE
                 AND internet_banking_active = TRUE THEN 'Fully Digital'
                WHEN mobile_app_active = TRUE
                  OR internet_banking_active = TRUE THEN 'Partially Digital'
                ELSE 'Non Digital'
            END AS digital_status
        FROM customers
    """,

    "sem_high_value_customers": """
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
        GROUP BY c.customer_id, c.monthly_income_xof
    """,

    "sem_at_risk_customers": """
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
                ELSE 'Other'
            END AS risk_driver
        FROM customer_scores cs
        WHERE cs.churn_risk_score > 60
           OR cs.days_since_last_txn > 60
           OR cs.complaint_count >= 2
    """,

    "sem_crosssell_eligible": """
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
          AND engagement_score > 60
    """,

    "sem_digitally_dormant_salary": """
        CREATE OR REPLACE VIEW sem_digitally_dormant_salary AS
        SELECT DISTINCT
            c.customer_id,
            c.full_name,
            c.monthly_income_xof,
            c.preferred_channel
        FROM customers c
        JOIN accounts a ON c.customer_id = a.customer_id
        WHERE a.salary_domiciled_flag = TRUE
          AND c.mobile_app_active     = FALSE
          AND c.internet_banking_active = FALSE
    """,

    "kpi_active_rate": """
        CREATE OR REPLACE VIEW kpi_active_rate AS
        SELECT
            COUNT(DISTINCT sa.customer_id) AS nb_active_clients,
            COUNT(DISTINCT c.customer_id)  AS nb_total_clients,
            ROUND(
                COUNT(DISTINCT sa.customer_id) * 100.0
                / COUNT(DISTINCT c.customer_id), 1
            ) AS active_rate_pct
        FROM customers c
        LEFT JOIN sem_active_customers sa
               ON c.customer_id = sa.customer_id
    """,

    "kpi_products_per_customer": """
        CREATE OR REPLACE VIEW kpi_products_per_customer AS
        SELECT
            ROUND(AVG(total_products), 2) AS avg_products_per_customer,
            MIN(total_products)           AS min_products,
            MAX(total_products)           AS max_products
        FROM customer_scores
    """,

    "kpi_balance_depth": """
        CREATE OR REPLACE VIEW kpi_balance_depth AS
        SELECT
            value_segment,
            COUNT(*)                       AS nb_clients,
            ROUND(AVG(avg_balance_xof), 0) AS avg_balance_xof,
            ROUND(SUM(avg_balance_xof), 0) AS total_balance_xof
        FROM customer_scores
        GROUP BY value_segment
        ORDER BY avg_balance_xof DESC
    """,

    "kpi_digital_adoption": """
        CREATE OR REPLACE VIEW kpi_digital_adoption AS
        SELECT
            COUNT(CASE WHEN is_digital = TRUE THEN 1 END) AS nb_digital,
            COUNT(*)                                       AS nb_total,
            ROUND(
                COUNT(CASE WHEN is_digital = TRUE THEN 1 END)
                * 100.0 / COUNT(*), 1
            ) AS digital_rate_pct
        FROM customer_scores
    """,

    "kpi_complaint_intensity": """
        CREATE OR REPLACE VIEW kpi_complaint_intensity AS
        SELECT
            ROUND(AVG(complaint_count), 2) AS avg_complaints_per_client,
            COUNT(CASE WHEN complaint_count > 0 THEN 1 END)
                                           AS clients_with_complaints,
            MAX(complaint_count)           AS max_complaints
        FROM customer_scores
    """,

    "kpi_offer_conversion": """
        CREATE OR REPLACE VIEW kpi_offer_conversion AS
        SELECT
            COUNT(*) AS total_offers,
            COUNT(CASE WHEN accepted_flag = TRUE THEN 1 END)
                AS accepted_offers,
            ROUND(
                COUNT(CASE WHEN accepted_flag = TRUE THEN 1 END)
                * 100.0 / COUNT(*), 1
            ) AS conversion_rate_pct,
            ROUND(AVG(expected_value_xof), 0) AS avg_offer_value_xof
        FROM offers
    """,

    "kpi_delinquency": """
        CREATE OR REPLACE VIEW kpi_delinquency AS
        SELECT
            COUNT(CASE WHEN days_past_due > 0  THEN 1 END) AS clients_delinquent,
            COUNT(CASE WHEN days_past_due > 30 THEN 1 END) AS clients_30dpd,
            COUNT(CASE WHEN days_past_due > 90 THEN 1 END) AS clients_90dpd,
            COUNT(*)                                        AS total_loan_clients
        FROM loans
    """,

    "ont_high_value_at_risk": """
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
        JOIN customer_scores cs    ON c.customer_id = cs.customer_id
        JOIN churn_predictions cp  ON c.customer_id = cp.customer_id
        WHERE cs.value_segment   = 'High Value'
          AND cs.churn_risk_score > 60
        ORDER BY cs.churn_risk_score DESC
    """,

    "ont_digitally_dormant_salary": """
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
        WHERE a.salary_domiciled_flag   = TRUE
          AND c.mobile_app_active        = FALSE
          AND c.internet_banking_active  = FALSE
    """,

    "ont_complaints_churn_risk": """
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
        JOIN churn_predictions cp ON c.customer_id = cp.customer_id
        WHERE cs.complaint_count   >= 2
          AND cs.churn_risk_score   > 50
        ORDER BY cs.complaint_count DESC, cs.churn_risk_score DESC
    """,

    "ont_crosssell_eligible": """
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
            SELECT customer_id,
                   MAX(expected_value_xof) AS expected_value_xof
            FROM offers
            WHERE accepted_flag = FALSE
            GROUP BY customer_id
        ) o ON c.customer_id = o.customer_id
        WHERE cs.crosssell_score  > 70
          AND cs.engagement_score > 60
        ORDER BY cs.crosssell_score DESC
    """,
}

# ── EXÉCUTION VUE PAR VUE ──────────────────────────────────────
success = 0
errors  = 0

for nom, sql in vues.items():
    try:
        con.execute(sql)
        print(f"  ✅ {nom}")
        success += 1
    except Exception as e:
        print(f"  ❌ {nom}")
        print(f"     Erreur : {e}")
        errors += 1

# ── RÉSUMÉ ─────────────────────────────────────────────────────
print("=" * 55)
print(f"  ✅ Réussi  : {success} vues")
print(f"  ❌ Erreurs : {errors} vues")

if errors == 0:
    print("\n🔥 Couche sémantique 100% opérationnelle !")

con.close()
