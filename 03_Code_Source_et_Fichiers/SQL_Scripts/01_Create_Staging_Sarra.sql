/* ============================================================
   Projet SONEDE BI - Zone de staging (SA_SONEDE) - Etudiant 2
   Objectifs 3 (distribution) et 9 (couverture territoriale)
   Regle : toutes les colonnes en NVARCHAR(255). SSIS convertira
   les types ensuite (Data Conversion). Noms alignes sur le
   dictionnaire de donnees (feuille Dictionnaire_Donnees).
   Le script peut etre relance sans erreur (DROP IF EXISTS).
   ============================================================ */
USE SA_SONEDE;
GO

/* 1) Fichier : volume-deau-distribue-par-la-sonede-1000-m3-ensemble-tunisie-3
      Feuille Feuil1, en-tetes ligne 1, 276 lignes (2002-2024, 12 mois/an) */
IF OBJECT_ID('dbo.SA_Distribution_Nat','U') IS NOT NULL DROP TABLE dbo.SA_Distribution_Nat;
CREATE TABLE dbo.SA_Distribution_Nat (
    Annee            NVARCHAR(255),   -- ANNEE
    Mois             NVARCHAR(255),   -- Mois (texte francais : Janvier ... Decembre)
    Volume_1000m3    NVARCHAR(255),   -- Volume_d'eau_distribue_par_SONEDE_1000m3
    Date_Chargement  DATETIME DEFAULT GETDATE()
);

/* 2) Fichier : volume-mensuel-distribue-par-gouvernorat-1000m3
      Feuille Feuil1 UNIQUEMENT (Feuil2 = copie ignoree), 156 lignes (2019-2024)
      Format LARGE : 12 colonnes de mois -> Unpivot dans SSIS */
IF OBJECT_ID('dbo.SA_Distribution_Gouv','U') IS NOT NULL DROP TABLE dbo.SA_Distribution_Gouv;
CREATE TABLE dbo.SA_Distribution_Gouv (
    Annee            NVARCHAR(255),
    Gouvernorat      NVARCHAR(255),   -- en fait : district/zone SONEDE ; contient la ligne 'Coefficient de pointe mensuelle'
    Janvier          NVARCHAR(255),
    Fevrier          NVARCHAR(255),
    Mars             NVARCHAR(255),
    Avril            NVARCHAR(255),
    Mai              NVARCHAR(255),
    Juin             NVARCHAR(255),
    Juillet          NVARCHAR(255),
    Aout             NVARCHAR(255),
    Septembre        NVARCHAR(255),
    Octobre          NVARCHAR(255),
    Novembre         NVARCHAR(255),
    Decembre         NVARCHAR(255),
    Date_Chargement  DATETIME DEFAULT GETDATE()
);

/* 3) Fichier : evolution-du-volume-produit-selon-la-source-en-million-de-metre-cube
      Feuille Feuil1, 486 lignes (2007-2024, 27 sources/an), unite = MILLIONS de m3 */
IF OBJECT_ID('dbo.SA_Production','U') IS NOT NULL DROP TABLE dbo.SA_Production;
CREATE TABLE dbo.SA_Production (
    Annee            NVARCHAR(255),
    Source_Eau       NVARCHAR(255),   -- 'Type-Site' dans une seule colonne (ex. Eaux Traitees-Fernana)
    Volume_Mm3       NVARCHAR(255),   -- Volume_produit_million_m3
    Date_Chargement  DATETIME DEFAULT GETDATE()
);

/* 4) Fichier : situation-de-la-desserte-en-eau-milliers-d-habitants2010-2023
      Feuille Feuil1, 1680 lignes = 14 ans x 24 gouvernorats x 5 types (format long) */
IF OBJECT_ID('dbo.SA_Desserte_Gouv','U') IS NOT NULL DROP TABLE dbo.SA_Desserte_Gouv;
CREATE TABLE dbo.SA_Desserte_Gouv (
    Annee               NVARCHAR(255),
    Gouvernorat         NVARCHAR(255),
    Type_Population     NVARCHAR(255),   -- Type_ de_ la_ population (5 valeurs)
    Population_Milliers NVARCHAR(255),   -- contient 18 '-' et 4 vides
    Date_Chargement     DATETIME DEFAULT GETDATE()
);

/* 5) Fichier : desserte-globale-annuelle-en-1000-habitants
      Feuille Feuil1, 24 lignes (2000-2023), un jeu de colonnes par mesure */
IF OBJECT_ID('dbo.SA_Desserte_Globale','U') IS NOT NULL DROP TABLE dbo.SA_Desserte_Globale;
CREATE TABLE dbo.SA_Desserte_Globale (
    Annee                         NVARCHAR(255),
    Effectif_Communal             NVARCHAR(255),   -- Effectif-population-Communal
    Effectif_NonCommunal          NVARCHAR(255),   -- Effectif-population-non- Communal
    Desservie_Communal_SONEDE     NVARCHAR(255),   -- Population-Communal-desservie-par-sonede
    Desservie_NonCommunal_SONEDE  NVARCHAR(255),   -- Population-non-Communal-desservie-par-sonede
    Desservie_NonCommunal_GR      NVARCHAR(255),   -- ...desservie-par-genie-rurale
    Date_Chargement               DATETIME DEFAULT GETDATE()
);
GO

/* Verification : doit lister les 5 tables SA_ */
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME LIKE 'SA[_]%' ORDER BY TABLE_NAME;
