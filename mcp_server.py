#!/usr/bin/env python3
"""
dataBank CI — Serveur MCP
Expose les données Customer 360 à un assistant IA via MCP
"""

import json
import duckdb
from mcp.server import Server
from mcp.server.stdio import stdio_server
from mcp.types import Tool, TextContent
import asyncio

# ─── Connexion DuckDB ───────────────────────────────────────────
DB_PATH = "databank_ci.duckdb"

def query_db(sql: str) -> list[dict]:
    """Exécute une requête SQL sur DuckDB et retourne les résultats."""
    try:
        con = duckdb.connect(DB_PATH, read_only=True)
        result = con.execute(sql).fetchdf()
        con.close()
        return result.to_dict(orient="records")
    except Exception as e:
        return [{"error": str(e)}]

# ─── Serveur MCP ────────────────────────────────────────────────
server = Server("databank-ci-mcp")

@server.list_tools()
async def list_tools() -> list[Tool]:
    return [
        Tool(
            name="get_at_risk_customers",
            description="Retourne les clients haute valeur à risque de churn (score churn > 60 ou inactifs depuis > 60 jours)",
            inputSchema={"type": "object", "properties": {
                "limit": {"type": "integer", "description": "Nombre max de clients à retourner", "default": 10}
            }}
        ),
        Tool(
            name="get_crosssell_opportunities",
            description="Retourne les clients éligibles au cross-sell avec les produits recommandés",
            inputSchema={"type": "object", "properties": {
                "limit": {"type": "integer", "description": "Nombre max de clients", "default": 10}
            }}
        ),
        Tool(
            name="get_customer_360",
            description="Retourne la fiche complète d'un client : produits, soldes, transactions, réclamations, alertes",
            inputSchema={"type": "object", "properties": {
                "customer_id": {"type": "string", "description": "ID du client"}
            }, "required": ["customer_id"]}
        ),
        Tool(
            name="get_portfolio_summary",
            description="Résumé global du portefeuille : nombre de clients, produits, balances, segments",
            inputSchema={"type": "object", "properties": {}}
        ),
        Tool(
            name="get_digitally_dormant_complaints",
            description="Réclamations fréquentes parmi les clients digitalement inactifs",
            inputSchema={"type": "object", "properties": {
                "limit": {"type": "integer", "default": 10}
            }}
        ),
        Tool(
            name="search_customers",
            description="Recherche des clients par segment, statut, ou produit détenu",
            inputSchema={"type": "object", "properties": {
                "segment": {"type": "string", "description": "Ex: Premium, Standard, Youth"},
                "status": {"type": "string", "description": "Ex: Active, Inactive"},
                "limit": {"type": "integer", "default": 10}
            }}
        ),
    ]

@server.call_tool()
async def call_tool(name: str, arguments: dict) -> list[TextContent]:
    limit = arguments.get("limit", 10)

    if name == "get_at_risk_customers":
        sql = f"""
        SELECT 
            customer_id,
            full_name,
            segment,
            churn_risk_score,
            days_since_last_txn,
            complaint_count,
            total_balance_xof,
            has_mobile_app
        FROM mart_customer_360
        WHERE churn_risk_score > 60 OR days_since_last_txn > 60
        ORDER BY churn_risk_score DESC
        LIMIT {limit}
        """

    elif name == "get_crosssell_opportunities":
        sql = f"""
        SELECT
            customer_id,
            full_name,
            segment,
            crosssell_score,
            recommended_products,
            total_balance_xof,
            has_loan,
            has_card
        FROM mart_crosssell_opportunities
        WHERE crosssell_score > 70
        ORDER BY crosssell_score DESC
        LIMIT {limit}
        """

    elif name == "get_customer_360":
        cid = arguments.get("customer_id", "")
        sql = f"""
        SELECT *
        FROM mart_customer_360
        WHERE customer_id = '{cid}'
        LIMIT 1
        """

    elif name == "get_portfolio_summary":
        sql = """
        SELECT
            COUNT(*) AS total_clients,
            COUNT(CASE WHEN is_active THEN 1 END) AS clients_actifs,
            COUNT(CASE WHEN has_loan THEN 1 END) AS avec_credit,
            COUNT(CASE WHEN has_card THEN 1 END) AS avec_carte,
            COUNT(CASE WHEN has_mobile_app THEN 1 END) AS utilisateurs_mobile,
            ROUND(AVG(total_balance_xof), 0) AS balance_moyenne_xof,
            ROUND(SUM(total_balance_xof), 0) AS balance_totale_xof,
            COUNT(DISTINCT segment) AS nb_segments
        FROM mart_customer_360
        """

    elif name == "get_digitally_dormant_complaints":
        sql = f"""
        SELECT
            c.complaint_type,
            COUNT(*) AS nb_reclamations,
            ROUND(AVG(m.churn_risk_score), 1) AS churn_moyen
        FROM complaints c
        JOIN mart_customer_360 m ON c.customer_id = m.customer_id
        WHERE m.has_mobile_app = FALSE
          AND m.internet_banking_active = FALSE
        GROUP BY c.complaint_type
        ORDER BY nb_reclamations DESC
        LIMIT {limit}
        """

    elif name == "search_customers":
        conditions = []
        if "segment" in arguments:
            conditions.append(f"segment = '{arguments['segment']}'")
        if "status" in arguments:
            active = arguments["status"].lower() == "active"
            conditions.append(f"is_active = {str(active).upper()}")
        where = "WHERE " + " AND ".join(conditions) if conditions else ""
        sql = f"""
        SELECT customer_id, full_name, segment, total_balance_xof,
               churn_risk_score, has_loan, has_card, has_mobile_app
        FROM mart_customer_360
        {where}
        ORDER BY total_balance_xof DESC
        LIMIT {limit}
        """
    else:
        return [TextContent(type="text", text=f"Outil inconnu : {name}")]

    results = query_db(sql)
    return [TextContent(type="text", text=json.dumps(results, ensure_ascii=False, indent=2))]


# ─── Lancement ──────────────────────────────────────────────────
async def main():
    async with stdio_server() as (read_stream, write_stream):
        await server.run(read_stream, write_stream, server.create_initialization_options())

if __name__ == "__main__":
    asyncio.run(main())