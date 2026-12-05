# SONEDE-BI · Étudiant 1 : Ressources hydriques et production d'eau potable

> Branche : `emnabensaid-barrages-production`
> Matière : Conception des tableaux de bord et scoring
> Auteur : _(ton nom)_

## 1. Périmètre

Cette branche couvre les **objectifs stratégiques 1 et 2** du projet, de la donnée brute jusqu'au tableau de bord.

| # | Objectif stratégique | KPI |
|---|---|---|
| 1 | Préserver les ressources hydriques | Taux de remplissage des barrages, volume des réserves, variation annuelle des réserves, nombre de barrages critiques |
| 2 | Optimiser la production d'eau potable | Volume produit par source, part de chaque source, croissance annuelle, production par pôle |

## 2. Architecture

```
Excel (data.gov.tn)
   │  SSIS : 01_Charger_Staging.dtsx
   ▼
SA_SONEDE (staging, données brutes en texte)
   │  SSIS : 02_Charger_DW.dtsx (nettoyage, clés, rejets, journal)
   ▼
SONEDE_DW (entrepôt, schéma en constellation)
   │  SSAS Tabulaire : SONEDE_Tabulaire (relations, hiérarchies, mesures DAX)
   ▼
Power BI : SONEDE_Ressources_Hydriques.pbix (page « Ressources hydriques »)
```

Le package `00_Master.dtsx` enchaîne le staging puis l'entrepôt.

## 3. Sources de données utilisées

| Fichier | Usage | Remarque |
|---|---|---|
| `SituationBarrages.xlsx` | Réserves, taux, apports de 36 barrages | 24 feuilles (nov. 2023 à oct. 2025), 2 dispositions de colonnes, nombres en texte |
| `evolution-du-volume-produit-selon-la-source-en-million-de-metre-cube.xlsx` | Production par source (27 sources, 2007-2024) | Unité : million de m³ |
| `ventillation-de-la-production-deau-potable-par-pole-en-mm3-1.xlsx` | Production par pôle (7 pôles, 2017-2024) | Ligne TOTAL à exclure |
| `nappe-profonde.xlsx`, `nappe-superficielle.xlsx`, `exploitation-totale-des-ressources-en-eau-souterraines-mm3.xlsx` | Profilés, non chargés | Couverture locale ou données recopiées (voir `Profilage_Etudiant1.xlsx`) |

Le détail des 24 anomalies repérées et leur correction est dans `01_Rapport_Technique/Profilage_Etudiant1.xlsx`.

`SituationBarrages_Staging.xlsx` est un fichier **dérivé** : il est produit par `SQL_Scripts/unifier_barrages.py` à partir du fichier d'origine, sans nettoyer les valeurs (le nettoyage est fait dans SSIS et SQL).

## 4. Modèle de l'entrepôt (`SONEDE_DW`)

Schéma en constellation : 3 tables de faits qui partagent la dimension temps.

| Table de faits | Grain | Lignes |
|---|---|---|
| `Fact_Situation_Barrage` | 1 barrage × 1 date (1er du mois) | 864 |
| `Fact_Production_Source` | 1 source × 1 année | 486 |
| `Fact_Production_Pole` | 1 pôle × 1 année | 56 |

Dimensions : `Dim_Temps` (partagée), `Dim_Barrage`, `Dim_Source`, `Dim_Pole`.
Tables techniques : `Log_ETL_Execution` (journal), `Rejet_ETL` (lignes rejetées).

Choix de conception :
- clés de substitution ; faits annuels rattachés au 1er janvier ;
- `Reserve_Mm3` et `Capacite_Mm3` sont des **stocks** (additifs entre barrages, pas dans le temps) ;
- le taux de remplissage est recalculé en DAX (Σ réserves ÷ Σ capacités), jamais moyenné ;
- `NULL` = valeur non renseignée, `0` = source non en service.

## 5. Mesures DAX principales

`Réserve Mm3`, `Réserve N-1 Mm3`, `Capacité Mm3`, `Taux Remplissage`, `Seuil Critique` (20 %), `Barrages Critiques`, `Variation Réserve N-1`, `Apports Cumulés Mm3`, `Nb Barrages`, `Volume Produit Mm3`, `Volume Produit N-1 Mm3`, `Croissance Production`, `Part Source`, `Part Dessalement`, `Production Pôle Mm3`.

## 6. Reproduire le projet

**Prérequis** : SQL Server (moteur) et SSMS, Visual Studio avec les extensions Integration Services et Analysis Services, Analysis Services en mode Tabulaire (instance `TABULAR`), Microsoft OLE DB Driver for SQL Server, Access Database Engine 64 bits, Power BI Desktop.

1. Créer les bases `SA_SONEDE` et `SONEDE_DW`.
2. Exécuter dans SSMS, dans l'ordre : `01_Create_Staging.sql`, `02_Dim_Temps_partagee.sql` (une seule fois pour l'équipe), `03_Create_DW_Etudiant1.sql`, `04_Fonctions_Nettoyage.sql`.
3. Lancer `00_Master.dtsx` (SSIS).
4. Exécuter `06_Reconciliation.sql` : tous les contrôles doivent être `OK` (détails dans `07_Reconciliation_Details.sql`).
5. Déployer le modèle sur `localhost\TABULAR` avec `Deploy_SONEDE_Tabulaire.json`, puis charger les données avec `Refresh_SONEDE_Tabulaire.json`.
6. Ouvrir `SONEDE_Ressources_Hydriques.pbix` (connexion dynamique à `localhost\TABULAR`, base `SONEDE_Tabulaire`).

> **Sécurité** : aucun mot de passe n'est enregistré dans le dépôt. Dans `Deploy_SONEDE_Tabulaire.json`, remplacer `MOT_DE_PASSE_ICI` par le mot de passe Windows, sans enregistrer le fichier modifié.

## 7. Contrôles de qualité

- Réconciliation du staging et de l'entrepôt : nombres de lignes, sommes des réserves par mois et par région, production par année, doublons, lignes orphelines, rejets (`06_Reconciliation.sql`).
- Chargement répétable : chaque exécution de `00_Master.dtsx` redonne les mêmes nombres de lignes.
- Journal des exécutions : `Log_ETL_Execution`.

## 8. Limites connues

- **Capacité des barrages** : absente du fichier source. Elle est estimée à partir du stock et du taux (`Source_Capacite = Derivee`). Quelques barrages (dont EL BREK) restent sans capacité et sont exclus du taux de remplissage. À remplacer par la capacité ONAGRI.
- **Production** : les fichiers par source et par pôle coïncident en 2017 mais divergent à partir de 2018 (écart d'environ 3 % en 2024). Voir la requête D2 dans `07_Reconciliation_Details.sql`.
- Les colonnes `Gouvernorat`, `Latitude`, `Longitude`, `Annee_Mise_Service` de `Dim_Barrage` sont vides en attendant l'enrichissement (source complémentaire).
- Le seuil critique de 20 % est une valeur de travail à justifier par une source.

## 9. Structure du dossier

```
01_Rapport_Technique/      profilage, captures, rapport
02_Presentation/           diapositives
03_Code_Source_et_Fichiers/
   Data_Sources/           fichiers Excel (originaux non modifiés)
   SQL_Scripts/            scripts SQL et unifier_barrages.py
   SSIS_ETL/               projet SSIS (staging, entrepôt, package maître)
   SSAS_Tabulaire/         modèle tabulaire et scripts de déploiement
   PowerBI_Reports/        rapport .pbix et thème
```
