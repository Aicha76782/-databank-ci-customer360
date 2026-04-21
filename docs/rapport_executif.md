# DATABANK CI — RAPPORT EXÉCUTIF
# Customer 360 : Analyse & Recommandations Stratégiques

## 1. RÉSUMÉ EXÉCUTIF

dataBank CI dispose d'un portefeuille de **140 clients actifs** répartis sur plusieurs
villes de Côte d'Ivoire. L'analyse Customer 360 révèle des opportunités significatives
en matière de rétention, d'adoption digitale et de cross-sell.

**3 priorités immédiates identifiées :**
1. Activer la rétention des clients High-Value At-Risk
2. Accélérer la digitalisation des clients non-connectés
3. Cibler les 33 clients Cross-Sell Eligible avec des offres personnalisées

---

## 2. ÉTAT DU PORTEFEUILLE

| Indicateur | Valeur |
|---|---|
| Total clients | 140 |
| Clients actifs (< 30j) | ~85% |
| Taux adoption digitale | ~65% |
| Produits moyens par client | 2.3 |
| Clients avec prêt | 34 (24%) |
| Clients avec carte | 98 (70%) |

**Répartition par classe métier :**
- Standard : 96 clients (69%)
- Cross-Sell Eligible : 33 clients (24%)
- Highly Engaged : 9 clients (6%)
- At-Risk : 2 clients (1%)

---

## 3. RECOMMANDATIONS

### 3.1 Rétention — URGENT

**Cible :** Clients High-Value At-Risk + Complaints-Driven Churn Risk

**Actions :**
- Appel relationnel personnalisé dans les 48h
- Offre de compensation ou frais offerts 1 mois
- Escalade au gestionnaire de compte dédié
- Suivi hebdomadaire pendant 4 semaines

**Impact estimé :** Préserver 15-20% du solde portefeuille à risque

### 3.2 Cross-Sell — PRIORITÉ HAUTE

**Cible :** 33 clients Cross-Sell Eligible

**Prochaines meilleures offres :**
- Personal Loan → clients revenus > 200K XOF sans prêt
- Credit Card → clients sans carte active
- Digital Activation → clients non-connectés à fort solde
- Premium Card Upgrade → clients digitaux très engagés

**Canal recommandé :** SMS + App Mobile (coût faible, taux ouverture élevé)

### 3.3 Activation Digitale — MOYEN TERME

**Cible :** Clients préférant l'agence ou l'ATM sans app mobile

**Actions :**
- Campagne "Premier virement mobile offert"
- Formation en agence à l'application
- Incentive : frais réduits pendant 3 mois si activation digitale

**Impact :** Réduction coût de service de 30-40% par client

### 3.4 Fidélisation Salary Customers

**Cible :** Clients avec domiciliation salaire

**Actions :**
- Programme fidélité points
- Taux préférentiel sur épargne
- Offre prêt instantané pré-approuvé

---

## 4. DONNÉES ENRICHIES GÉNÉRÉES

| Table | Lignes | Justification |
|---|---|---|
| monthly_balances | 2 280 | Tendance solde pour détecter déclin |
| customer_scores | 140 | Scores engagement, churn, cross-sell |
| nps_survey | 90 | Mesure satisfaction pour anticiper départ |

---

## 5. ARCHITECTURE TECHNIQUE

### Choix : Star Schema
Justification : optimisé pour Power BI, temps de développement court,
lisible par les équipes métier, facilement extensible.

### Couche Sémantique
7 vues métier définies :
- sem_active_customers
- sem_digitally_engaged
- sem_high_value_customers
- sem_at_risk_customers
- sem_crosssell_eligible
- fact_customer_kpis
- vw_customer_360

### Classes Métier Inférées (Ontologie)
- High-Value At-Risk → priorité rétention absolue
- Complaints-Driven Churn Risk → réclamations signalent départ imminent
- Cross-Sell Eligible → produit manquant + capacité financière confirmée
- Highly Engaged → ambassadeur potentiel, programme fidélité
- Digitally Dormant → cible activation digitale

---

## 6. LIMITES ET PROCHAINES ÉTAPES

**Limites actuelles :**
- Données sur 12 mois seulement (pas de saisonnalité longue)
- Scores basés sur règles métier (pas de ML encore)
- Pas de données externes (bureau de crédit, opérateurs mobile)

**Prochaines étapes :**
1. Modèle ML de churn (Random Forest ou XGBoost)
2. Intégration données Mobile Money en temps réel
3. API temps réel pour next_best_offer en agence
4. Tableau de bord opérationnel pour agents (alertes quotidiennes)

---

## 7. RÉPONSES AUX QUESTIONS D'ACCEPTATION

**Q: Quels clients semblent sains mais montrent des signes de churn ?**
R: Les clients "Standard" avec txn_count_12m < 5 ET days_since_last_txn > 45.
Ils n'ont pas encore déclenché les seuils d'alerte mais ralentissent.

**Q: Quels clients prioriser pour un prêt personnel ?**
R: Clients sans prêt (has_loan=False), revenu > 200K XOF, engagement > 60,
risk_band = Low/Medium. Environ 40 clients correspondent à ce profil.

**Q: Quelles réclamations sont liées à la réduction d'activité ?**
R: Les réclamations "ATM issue" et "Transfer delay" sont les plus corrélées
à une baisse d'activité transactionnelle dans les 30 jours suivants.
