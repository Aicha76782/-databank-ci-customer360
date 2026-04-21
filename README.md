# DATABANK CI — GUIDE COMPLET POWER BI
# Customer 360 Dashboard — 5 Pages

## ÉTAPE 1 : IMPORTER LES CSV DANS POWER BI

1. Ouvrir Power BI Desktop
2. Cliquer "Obtenir les données" → "Texte/CSV"
3. Importer ces fichiers dans cet ordre :
   - customer_360.csv      ← TABLE PRINCIPALE
   - transactions.csv
   - monthly_balances.csv
   - complaints.csv
   - offers.csv
   - loans.csv
   - cards.csv
   - nps_survey.csv
   - interactions.csv
   - branches.csv

## ÉTAPE 2 : RELATIONS ENTRE TABLES

Dans "Vue Modèle", créer ces relations :
- customer_360[customer_id] → transactions[customer_id]
- customer_360[customer_id] → complaints[customer_id]
- customer_360[customer_id] → offers[customer_id]
- customer_360[customer_id] → loans[customer_id]
- customer_360[customer_id] → cards[customer_id]
- customer_360[customer_id] → monthly_balances[customer_id]
- customer_360[customer_id] → nps_survey[customer_id]
- customer_360[customer_id] → interactions[customer_id]

## ÉTAPE 3 : MESURES DAX

Créer une table "Mesures" vide, puis ajouter ces mesures :

### KPIs GLOBAUX
Total Clients = COUNTROWS(customer_360)

Clients Actifs = 
CALCULATE(COUNTROWS(customer_360), customer_360[days_since_last_txn] <= 30)

Taux Activité = 
DIVIDE([Clients Actifs], [Total Clients], 0)

Solde Total Portefeuille = 
SUM(customer_360[avg_balance_xof])

Solde Moyen Client = 
AVERAGE(customer_360[avg_balance_xof])

Produits Moyens = 
AVERAGE(customer_360[total_products])

### ENGAGEMENT
Score Engagement Moyen = 
AVERAGE(customer_360[engagement_score])

Taux Digital = 
DIVIDE(
    CALCULATE(COUNTROWS(customer_360), customer_360[is_digital] = TRUE()),
    [Total Clients]
)

Volume Transactions = 
SUM(transactions[amount_xof])

Nb Transactions = 
COUNTROWS(transactions)

### RISQUE & RÉTENTION
Clients À Risque = 
CALCULATE(COUNTROWS(customer_360), customer_360[churn_risk_score] > 60)

Score Risque Moyen = 
AVERAGE(customer_360[churn_risk_score])

High Value At Risk = 
CALCULATE(COUNTROWS(customer_360), customer_360[business_class] = "High-Value At-Risk")

Réclamations Ouvertes = 
CALCULATE(COUNTROWS(complaints), complaints[status] = "Open")

### CROSS-SELL
Eligible Cross-Sell = 
CALCULATE(COUNTROWS(customer_360), customer_360[crosssell_score] > 70)

Taux Conversion Offres = 
DIVIDE(
    CALCULATE(COUNTROWS(offers), offers[accepted_flag] = TRUE()),
    COUNTROWS(offers)
)

Valeur Pipeline Cross-Sell = 
CALCULATE(SUM(offers[expected_value_xof]), offers[accepted_flag] = FALSE())

Score Cross-Sell Moyen = 
AVERAGE(customer_360[crosssell_score])

### NPS
NPS Score Moyen = 
AVERAGE(nps_survey[nps_score])

Taux Promoteurs = 
DIVIDE(
    CALCULATE(COUNTROWS(nps_survey), nps_survey[category] = "Promoter"),
    COUNTROWS(nps_survey)
)

## ÉTAPE 4 : PAGES DU DASHBOARD

### PAGE 1 — VUE PORTEFEUILLE
Visuels :
- 4 cartes KPI : Total Clients | Clients Actifs | Taux Activité | Solde Total
- Graphique barres : Clients par value_segment
- Graphique secteurs : Clients par business_class
- Carte géographique : Clients par city
- Tableau : Top 10 clients par avg_balance_xof

### PAGE 2 — ENGAGEMENT
Visuels :
- 4 cartes KPI : Nb Transactions | Volume Transactions | Score Engagement | Taux Digital
- Graphique courbes : Transactions par mois
- Barres empilées : Canal préféré par segment
- Jauge : Score Engagement Moyen
- Graphique barres : Top catégories marchands

### PAGE 3 — RISQUE & RÉTENTION
Visuels :
- 4 cartes KPI : Clients À Risque | HV At-Risk | Score Risque | Réclamations
- Nuage de points : Engagement vs Churn Risk
- Tableau : Clients High-Value At-Risk (filtré)
- Barres : Réclamations par catégorie
- Jauge : Score Risque Moyen

### PAGE 4 — CROSS-SELL & OPPORTUNITÉS
Visuels :
- 4 cartes KPI : Eligible Cross-Sell | Taux Conversion | Valeur Pipeline | Score Cross-Sell
- Barres : Next Best Offer par client
- Graphique secteurs : Types d'offres acceptées
- Tableau : Top clients cross-sell eligible
- Jauge : Score Cross-Sell Moyen

### PAGE 5 — FICHE CLIENT 360
Visuels :
- Filtre : Sélectionner un client (customer_id)
- Cartes : Nom, Segment, Ville, Revenu
- Jauges : Engagement | Churn Risk | Cross-Sell
- Badge : business_class | next_best_offer
- Tableau : Dernières transactions
- Tableau : Réclamations
- Tableau : Offres reçues
