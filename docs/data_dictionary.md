# DICTIONNAIRE DE DONNÉES — DATABANK CI

## TABLE : customers (140 lignes)
| Colonne | Type | Description |
|---|---|---|
| customer_id | VARCHAR | Identifiant unique client (ex: C0001) |
| full_name | VARCHAR | Nom complet |
| gender | VARCHAR | Genre (M/F) |
| date_of_birth | DATE | Date de naissance |
| city | VARCHAR | Ville de résidence |
| district | VARCHAR | Quartier |
| occupation | VARCHAR | Profession |
| segment | VARCHAR | Segment commercial (Mass, Premium...) |
| monthly_income_xof | INTEGER | Revenu mensuel en XOF |
| onboarding_date | DATE | Date d'ouverture du compte |
| primary_branch_id | VARCHAR | Agence principale |
| preferred_channel | VARCHAR | Canal préféré |
| mobile_app_active | BOOLEAN | App mobile activée |
| internet_banking_active | BOOLEAN | Banque en ligne activée |
| mobile_money_linked | BOOLEAN | Mobile money lié |
| kyc_level | VARCHAR | Niveau KYC (Standard/Enhanced) |
| risk_band | VARCHAR | Bande de risque (Low/Medium/High) |
| marketing_opt_in | BOOLEAN | Consentement marketing |
| last_contact_date | DATE | Dernier contact commercial |
| marital_status | VARCHAR | Situation matrimoniale |

## TABLE : accounts (190 lignes)
| Colonne | Type | Description |
|---|---|---|
| account_id | VARCHAR | Identifiant compte |
| customer_id | VARCHAR | Référence client |
| account_type | VARCHAR | Type (Current/Savings) |
| currency | VARCHAR | Devise (XOF) |
| open_date | DATE | Date d'ouverture |
| status | VARCHAR | Statut (Open/Closed) |
| branch_id | VARCHAR | Agence |
| avg_balance_90d_xof | INTEGER | Solde moyen 90 jours |
| current_balance_xof | INTEGER | Solde actuel |
| salary_domiciled_flag | BOOLEAN | Salaire domicilié |
| overdraft_limit_xof | INTEGER | Limite de découvert |

## TABLE : customer_scores (ENRICHIE — 140 lignes)
| Colonne | Type | Description |
|---|---|---|
| engagement_score | FLOAT | Score 0-100 (activité + digital + produits) |
| churn_risk_score | FLOAT | Score 0-100 (inactivité + réclamations) |
| crosssell_score | FLOAT | Score 0-100 (produits manquants + revenu) |
| value_segment | VARCHAR | High Value / Mid Value / Mass |
| business_class | VARCHAR | Classe métier inférée |
| next_best_offer | VARCHAR | Prochaine meilleure offre recommandée |
| days_since_last_txn | INTEGER | Jours depuis dernière transaction |
| total_products | INTEGER | Nombre total de produits détenus |
| has_loan | BOOLEAN | Détenteur d'un prêt |
| has_card | BOOLEAN | Détenteur d'une carte |
| is_digital | BOOLEAN | Utilisateur digital actif |
| complaint_count | INTEGER | Nombre de réclamations |
| txn_count_12m | INTEGER | Transactions sur 12 mois |

## CLASSES MÉTIER — ONTOLOGIE
| Classe | Règle de déclenchement |
|---|---|
| High-Value At-Risk | churn_risk > 60 ET value_segment = 'High Value' |
| Complaints-Driven Churn Risk | complaint_count >= 2 ET churn_risk > 50 |
| Cross-Sell Eligible | crosssell_score > 70 ET engagement_score > 60 |
| Highly Engaged | engagement_score > 75 |
| At-Risk | churn_risk > 60 |
| Standard | Aucune règle déclenchée |
