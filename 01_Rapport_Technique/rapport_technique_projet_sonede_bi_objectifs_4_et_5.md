# Rapport technique — Projet SONEDE-BI (Objectifs 4 et 5)

**Établissement / Module :** Projet Décisionnel (BI) — Évaluation DS1

**Date limite de dépôt :** Samedi 05/12/2026

**Réalisé par :**

* **Nour Saghair** — Groupe TD : *\[À compléter\]*

## Introduction

Dans le cadre du projet décisionnel **SONEDE-BI**, la démarche entreprise vise à exploiter les données liées à la gestion de l'eau et à l'état du réseau afin d'appuyer le suivi du rendement hydrique et l'amélioration de la maintenance des infrastructures. Les travaux présentés dans ce rapport couvrent l'ensemble de la chaîne décisionnelle mise en place pour les **Objectifs 4 et 5** au sein du répertoire **`03_Code_Source_et_Fichiers`**, depuis la définition des indicateurs clés (`KPI`), la préparation des données et l'alimentation `ETL` jusqu'à la modélisation multidimensionnelle, les calculs analytiques, la visualisation interactive sous **Power BI** et la gestion de versions sur **GitHub**.

## 1. Matrice d'alignement des KPI (Objectifs 4 et 5)

| Objectif | KPI / Indicateur | Définition / Formule de calcul | Sources & Dimensions associées | Visualisation (`SONEDE_BI_Rapport.pbix`) | 
| ----- | ----- | ----- | ----- | ----- | 
| **Objectif 4 : Bilan hydrique & rendement** | **Volume Produit** (`1000m3`) | Volume total d'eau produit et injecté dans le système (en milliers de $\text{m}^3$) | `SONEDE_DW`, `Dim Temps.dim`, `Dim Perimetre Obj4.dim` | `objectif 4-bilan eau` | 
| **Objectif 4 : Bilan hydrique & rendement** | **Volume Distribué** (`1000m3`) | Volume total d'eau mis en distribution sur le réseau (en milliers de $\text{m}^3$) | `SONEDE_DW`, `Dim Temps.dim`, `Dim Perimetre Obj4.dim` | `objectif 4-bilan eau` | 
| **Objectif 4 : Bilan hydrique & rendement** | **Volume Facturé** (`1000m3`) | Volume d'eau effectivement consommé et facturé aux abonnés (en milliers de $\text{m}^3$) | `SONEDE_DW`, `Dim Temps.dim`, `Dim Perimetre Obj4.dim` | `objectif 4-bilan eau` | 
| **Objectif 4 : Bilan hydrique & rendement** | **Volume Non Facturé** (`1000m3`) | Volume d'eau non facturé (pertes techniques, fuites ou pertes commerciales) : $\text{Volume Distribué} - \text{Volume Facturé}$ | `SONEDE_DW`, `Dim Temps.dim`, `Dim Perimetre Obj4.dim` | `objectif 4-bilan eau` (par `Annee` et par `Libelle`) | 
| **Objectif 4 : Bilan hydrique & rendement** | **Taux de Rendement** (`%`) | Ratio de valorisation de l'eau distribuée (en %) : $\frac{\text{Volume Facturé}}{\text{Volume Distribué}} \times 100$ | `SONEDE_DW`, `Dim Temps.dim`, `Dim Perimetre Obj4.dim` | `objectif 4-bilan eau` (`Taux Rendement Pct par Annee`) | 
| **Objectif 5 : Incidents réseau** | **Nombre d'Incidents** | Nombre total d'incidents enregistrés sur le réseau par période et type de réseau | `SONEDE_DW`, `Dim Temps.dim`, `Dim Reseau Incident Obj5.dim` | `objectif 5-incidents` (par `Annee` et par `Type Reseau`) | 

## 2. Étude des sources de données, SSMS et scripts SQL (`Data_Sources` & `SQL_Scripts`)

Les données sources exploitées ont été centralisées et analysées dans le dossier **`Data_Sources`**. L'administration et la structuration de l'entrepôt de données **`SONEDE_DW`** sous **SQL Server 2022** ont été assurées via **SQL Server Management Studio (`SSMS`)** à l'aide des scripts enregistrés dans **`SQL_Scripts`**, notamment **`script1.sql`** et **`script2.sql`**, afin d'établir les tables de dimensions et de faits nécessaires au stockage des indicateurs liés aux **Objectifs 4 et 5**.

L'alimentation initiale des données brutes issues de **`Data_Sources`** vers **`SONEDE_DW`** a été réalisée sous **SSMS** à l'aide des assistants intégrés (**`Tasks > Import Flat File`** pour les fichiers `CSV` et **`Tasks > Import Data`** pour les fichiers `Excel` ou les tables préexistantes), permettant de valider les types de colonnes et l'intégrité des enregistrements avant le traitement automatisé.

## 3. Intégration et alimentation ETL avec SSIS (`SSIS_ETL`)

Au sein de l'arborescence **`SSIS_ETL/SONEDE_ETL/SONEDE_ETL`**, le projet **`SONEDE_ETL.dtproj`** a été développé sous Visual Studio à l'aide de **SQL Server Integration Services** (`SSIS`), accompagné de ses fichiers de configuration et de connexion (`Project.params` et `SONEDE_ETL.database`) ainsi que des dossiers de compilation (`bin` et `obj`). Ce projet intègre notamment le package **`ETL_Objectif4_5`**, dédié à l'extraction, la transformation et le chargement (`ETL`) des données des **Objectifs 4 et 5** vers l'entrepôt **`SONEDE_DW`**, garantissant ainsi la cohérence et la fiabilité des données chargées.

## 4. Modélisation multidimensionnelle et calculs SSAS (`SSAS_Tabulaire`)

### 4.1 Architecture du cube et dimensions

À partir de l'entrepôt de données **`SONEDE_DW`**, la couche analytique a été mise en place dans **`SSAS_Tabulaire/SONEDE_SSAS/SONEDE_SSAS`** via le projet **`SONEDE_SSAS.dwproj`** sous **SQL Server Analysis Services** (instance **`SSAS2022`**). Ce composant s'appuie sur la source de données **`SONEDE_DW.ds`**, la vue **`SONEDE_DW_DSV.dsv`** et le cube **`SONEDE_DW_DSV.cube`** (avec **`SONEDE_DW_DSV.partitions`**), et organise l'analyse autour des dimensions suivantes :

* **`Dim Temps.dim`** pour l'analyse temporelle

* **`Dim Perimetre Obj4.dim`** dédiée au périmètre et au bilan hydrique de l'Objectif 4

* **`Dim Reseau Incident Obj5.dim`** dédiée aux réseaux et aux incidents de l'Objectif 5

### 4.2 Calculs et mesures analytiques SSAS

Au sein du cube **`SONEDE_DW_DSV.cube`**, les calculs et mesures analytiques ont été configurés pour permettre l'agrégation dynamique selon les différents axes d'analyse :

* **Mesures de volumes hydriques (Objectif 4) :** agrégation par somme (`SUM`) des indicateurs `Volume Produit 1000m3`, `Volume Distribue 1000m3`, `Volume Facture 1000m3` et `Volume Non Facture 1000m3`, croisés avec `Dim Temps.dim` et `Dim Perimetre Obj4.dim`.

* **Indicateur de performance / rendement (`Taux Rendement Pct`) :** évaluation du pourcentage de rendement hydrique sur la période étudiée, mettant en évidence la baisse progressive d'environ `85 %` autour de `2000` à moins de `70 %` après `2020`.

* **Mesures d'incidents réseau (Objectif 5) :** comptage et agrégation (`SUM` / `COUNT`) du nombre d'incidents selon **`Dim Temps.dim`** et **`Dim Reseau Incident Obj5.dim`** (`Branchements`, `Distribution`, `Adduction`), soulignant le pic supérieur à `200K` aux alentours de `2017` et la prédominance des `Branchements`.

## 5. Visualisation des données et tableaux de bord (`PowerBI_Reports`)

Le rapport interactif **`SONEDE_BI_Rapport.pbix`** a été conçu sous **Power BI Desktop** en connexion active avec **`SONEDE_SSAS`** et enregistré dans **`03_Code_Source_et_Fichiers/PowerBI_Reports`**. Il se compose de deux pages principales :

* **Page `objectif 4-bilan eau` :** consacrée au suivi des équilibres hydriques, de l'efficacité du réseau et des pertes :

  * Comparaison des volumes d'eau par année (`Annee`) : `Volume Produit 1000m3`, `Volume Distribue 1000m3`, `Volume Facture 1000m3` et `Volume Non Facture 1000m3`

  * Évolution du taux de rendement (`Taux Rendement Pct par Annee`) sous forme de courbe, illustrant une baisse progressive d'environ `85 %` en `2000` à moins de `70 %` après `2020`

  * Analyse des volumes non facturés par périmètre (`Volume Non Facture 1000m3 par Libelle`), mettant en évidence un volume dépassant `3M` sur `Ensemble Tunisie`

* **Page `objectif 5-incidents` :** consacrée à l'analyse des pannes et incidents sur le réseau avec filtrage dynamique :

  * Répartition du nombre d'incidents par type de réseau (`Nombre Incidents par Type Reseau et Annee`) entre `Branchements`, `Distribution` et `Adduction`, avec une forte concentration sur `Branchements` (dépassant `200K`)

  * Évolution annuelle des incidents (`Nombre Incidents par Annee`), marquée par une hausse depuis moins de `100K` jusqu'à un pic supérieur à `200K` aux alentours de `2017`, suivie d'une relative stabilisation

  * Filtrage interactif via un **`Segment`** sur l'année (`2002` – `2024`) permettant d'actualiser dynamiquement les visuels de la page

## 6. Gestion de versions sur GitHub

L'ensemble des développements et le fichier **`SONEDE_BI_Rapport.pbix`** ont été suivis et publiés sur le dépôt **`SONEDE-BI`** hébergé sur **GitHub** via l'invite de commandes (`CMD`) sur la branche dédiée **`saghairnour-objectif4-5`** à l'aide des commandes `git add .`, `git commit` et `git push origin saghairnour-objectif4-5`. Cette organisation assure la traçabilité des modifications, la sauvegarde des livrables et l'intégration fluide de la contribution au sein du projet.

## 7. Matrice de participation individuelle (Objectifs 4 et 5)

| Membre (Nom & Prénom) | Groupe TD | Objectifs assignés | Rôle / Responsabilités | Livrables & Composantes réalisées | 
| ----- | ----- | ----- | ----- | ----- | 
| **Nour Saghair** |  *A01* | **Objectif 4** (Bilan hydrique & rendement) et **Objectif 5** (Incidents réseau) | Développement BI, préparation des données, alimentation ETL, modélisation multidimensionnelle et restitution Power BI | `SQL_Scripts` (`script1.sql`, `script2.sql`), `SSIS_ETL` (`ETL_Objectif4_5`), `SSAS` (`SONEDE_DW_DSV.cube`, `Dim Temps.dim`, `Dim Perimetre Obj4.dim`, `Dim Reseau Incident Obj5.dim`), `SONEDE_BI_Rapport.pbix`, branche `saghairnour-objectif4-5` | 

## Conclusion

La mise en œuvre de cette chaîne décisionnelle pour les **Objectifs 4 et 5** — reliant la préparation des données (`Data_Sources`, `SQL_Scripts`), l'alimentation automatisée via `SSIS` (`SONEDE_ETL` et le package `ETL_Objectif4_5`), la modélisation analytique via `SSAS` (`SONEDE_DW_DSV.cube`) et la restitution visuelle sous **Power BI** (`SONEDE_BI_Rapport.pbix`) — offre un outil clair et interactif d'aide à la décision. Les tableaux de bord obtenus permettent de mieux suivre l'évolution du rendement hydrique, d'identifier les zones où l'eau non facturée est la plus importante et de cibler les actions de maintenance sur les réseaux les plus exposés aux incidents.