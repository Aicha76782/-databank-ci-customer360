import json, duckdb

DB_PATH = "databank_ci.duckdb"

def query_db(sql):
    try:
        con = duckdb.connect(DB_PATH, read_only=True)
        r = con.execute(sql).fetchdf()
        con.close()
        return r.to_dict(orient="records")
    except Exception as e:
        return [{"error": str(e)}]

def ask(question, sql, recommandation):
    print(f"\n{'='*55}")
    print(f"Question : {question}")
    print('='*55)
    data = query_db(sql)
    print(f"\nDonnees DuckDB :")
    for row in data[:5]:
        print(f"  {row}")
    print(f"\nRecommandation IA :\n{recommandation}")

print("\n=== dataBank CI - Agent IA Customer 360 ===\n")

ask(
    "Resume du portefeuille dataBank CI.",
    "SELECT COUNT(*) AS total_clients, COUNT(CASE WHEN is_active THEN 1 END) AS actifs, ROUND(SUM(total_current_balance_xof),0) AS balance_totale FROM mart_customer_360",
    "Le portefeuille montre des opportunites de croissance. Priorite : activer les clients inactifs et approfondir les produits chez les clients actifs."
)

ask(
    "Quels clients sont a risque de churn ?",
    "SELECT customer_id, full_name, segment, churn_risk_score, days_since_last_txn FROM mart_customer_360 WHERE churn_risk_score > 60 ORDER BY churn_risk_score DESC LIMIT 5",
    "Ces clients montrent des signaux d'alerte. Action immediate : appel personnalise, offre de retention et reduction des frais."
)

ask(
    "Quels clients prioriser pour le cross-sell ?",
    "SELECT customer_id, full_name, segment, crosssell_score, value_segment FROM mart_crosssell_opportunities WHERE crosssell_score > 70 ORDER BY crosssell_score DESC LIMIT 5",
    "Ces clients sont matures et engages. Produits recommandes : credit consommation, carte premium, epargne automatique."
)