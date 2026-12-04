USE SONEDE_DW;
GO

/* =========================
   DIM_TEMPS
========================= */

DELETE FROM Dim_Temps;
GO

INSERT INTO Dim_Temps (Temps_Key, Annee)
SELECT DISTINCT Annee, Annee
FROM SA_SONEDE.dbo.STG_Distribution

UNION

SELECT DISTINCT Annee, Annee
FROM SA_SONEDE.dbo.STG_Fuites

UNION

SELECT DISTINCT Annee, Annee
FROM SA_SONEDE.dbo.STG_Casses

UNION

SELECT DISTINCT Annee, Annee
FROM SA_SONEDE.dbo.STG_Qualite;
GO


/* =========================
   DIM_REGION
========================= */

INSERT INTO Dim_Region (Nom_Region)
SELECT DISTINCT Region
FROM SA_SONEDE.dbo.STG_Branchements
WHERE Region IS NOT NULL;
GO


/* =========================
   DIM_USAGE
========================= */

INSERT INTO Dim_Usage(Type_Usage)
VALUES
('Domestique Branche'),
('Domestique Non Branche'),
('Commerce'),
('Administration'),
('Municipal'),
('Industrie'),
('Tourisme'),
('Divers');
GO


/* =========================
   FACT_QUALITE
========================= */

INSERT INTO Fact_Qualite
(
    Temps_Key,
    Nombre_Prelevements,
    Nombre_Cas_Impropres,
    Pourcentage_Cas_Impropres
)
SELECT
    Annee,
    Nombre_Prelevements,
    Nombre_Cas_Impropres,
    Pourcentage_Cas_Impropres
FROM SA_SONEDE.dbo.STG_Qualite;
GO


/* =========================
   FACT_DISTRIBUTION
========================= */

INSERT INTO Fact_Distribution
(
    Temps_Key,
    Volume_Distribue_1000m3
)
SELECT
    Annee,
    Volume_Distribue_1000m3
FROM SA_SONEDE.dbo.STG_Distribution;
GO


/* =========================
   FACT_FUITES
========================= */

INSERT INTO Fact_Fuites
(
    Temps_Key,
    Adduction,
    Distribution,
    Branchement
)
SELECT
    Annee,
    Adduction,
    Distribution,
    Branchement
FROM SA_SONEDE.dbo.STG_Fuites;
GO


/* =========================
   FACT_CASSES
========================= */

INSERT INTO Fact_Casses
(
    Temps_Key,
    Adduction_Casses_Spontanees,
    Adduction_Casses_Provoquees,
    Distribution_Casses_Spontanees,
    Distribution_Casses_Provoquees
)
SELECT
    Annee,
    Adduction_Casses_Spontanees,
    Adduction_Casses_Provoquees,
    Distribution_Casses_Spontanees,
    Distribution_Casses_Provoquees
FROM SA_SONEDE.dbo.STG_Casses;
GO


/* =========================
   FACT_ABONNES
========================= */

INSERT INTO Fact_Abonnes
(
    Temps_Key,
    Domestique_Branche,
    Domestique_Non_Branche,
    Commerce,
    Administration,
    Municipal,
    Industrie,
    Tourisme,
    Divers
)
SELECT
    CAST(LEFT(Annee_Trimestre,4) AS INT),
    Domestique_Branche,
    Domestique_Non_Branche,
    Commerce,
    Administration,
    Municipal,
    Industrie,
    Tourisme,
    Divers
FROM SA_SONEDE.dbo.STG_Abonnes;
GO


/* =========================
   FACT_BRANCHEMENTS
========================= */

INSERT INTO Fact_Branchements
(
    Region_Key,
    Entreprise,
    SONEDE,
    Total_Branchements
)
SELECT
    R.Region_Key,
    B.Entreprise,
    B.SONEDE,
    B.Total_Branchements
FROM SA_SONEDE.dbo.STG_Branchements B
INNER JOIN Dim_Region R
ON B.Region = R.Nom_Region;

/*//////////// */
GO
USE SONEDE_DW;
GO
CREATE TABLE dbo.Dim_Source (
    Source_Key   INT IDENTITY(1,1) PRIMARY KEY,
    Type_Source  NVARCHAR(50)  NOT NULL,
    Nom_Source   NVARCHAR(100) NOT NULL,
    CONSTRAINT UQ_Dim_Source UNIQUE (Type_Source, Nom_Source)
);
GO
CREATE TABLE dbo.Fact_Production (
    Production_Key         INT IDENTITY(1,1) PRIMARY KEY,
    Temps_Key              INT NOT NULL REFERENCES dbo.Dim_Temps(Temps_Key),
    Source_Key             INT NOT NULL REFERENCES dbo.Dim_Source(Source_Key),
    Volume_Produit_Mm3     DECIMAL(18,6) NULL,
    Volume_Produit_1000m3  DECIMAL(18,3) NULL
);
GO

USE SONEDE_DW;
GO
INSERT INTO dbo.Dim_Source (Type_Source, Nom_Source)
SELECT DISTINCT Type_Ressource, Site
FROM SA_SONEDE.dbo.STG_Production;

INSERT INTO dbo.Fact_Production (Temps_Key, Source_Key, Volume_Produit_Mm3, Volume_Produit_1000m3)
SELECT t.Temps_Key, s.Source_Key, p.Volume_Produit_Mm3, p.Volume_Produit_1000m3
FROM SA_SONEDE.dbo.STG_Production p
JOIN dbo.Dim_Temps t   ON t.Annee = p.Annee
JOIN dbo.Dim_Source s  ON s.Type_Source = p.Type_Ressource AND s.Nom_Source = p.Site;
GO

USE SONEDE_DW;
SELECT COUNT(*) AS Nb_Lignes,
       SUM(CASE WHEN Volume_Produit_Mm3 IS NULL THEN 1 ELSE 0 END) AS Nb_Null
FROM dbo.Fact_Production;

SELECT p.Annee, p.Prod_1000m3, d.Dist_1000m3,
       CAST(100.0 * d.Dist_1000m3 / p.Prod_1000m3 AS DECIMAL(5,1)) AS Rendement_Pct
FROM (SELECT t.Annee, SUM(f.Volume_Produit_1000m3) AS Prod_1000m3
      FROM dbo.Fact_Production f JOIN dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key GROUP BY t.Annee) p
JOIN (SELECT t.Annee, SUM(f.Volume_Distribue_1000m3) AS Dist_1000m3
      FROM dbo.Fact_Distribution f JOIN dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key GROUP BY t.Annee) d
  ON d.Annee = p.Annee
ORDER BY p.Annee;

/* SONEDE-BI | Bochra | Objectif 10 | Chargement de Fact_Production dans SONEDE_DW */
USE SONEDE_DW;
GO
IF OBJECT_ID('dbo.Dim_Source') IS NULL
CREATE TABLE dbo.Dim_Source (
    Source_Key   INT IDENTITY(1,1) PRIMARY KEY,
    Type_Source  NVARCHAR(50)  NOT NULL,
    Nom_Source   NVARCHAR(100) NOT NULL,
    CONSTRAINT UQ_Dim_Source UNIQUE (Type_Source, Nom_Source)
);
GO
IF OBJECT_ID('dbo.Fact_Production') IS NULL
CREATE TABLE dbo.Fact_Production (
    Production_Key         INT IDENTITY(1,1) PRIMARY KEY,
    Temps_Key              INT NOT NULL REFERENCES dbo.Dim_Temps(Temps_Key),
    Source_Key             INT NOT NULL REFERENCES dbo.Dim_Source(Source_Key),
    Volume_Produit_Mm3     DECIMAL(18,6) NULL,
    Volume_Produit_1000m3  DECIMAL(18,3) NULL
);
GO
-- Chargement (rejouable) : on vide le fait avant de le recharger
TRUNCATE TABLE dbo.Fact_Production;

INSERT INTO dbo.Dim_Source (Type_Source, Nom_Source)
SELECT DISTINCT p.Type_Ressource, p.Site
FROM SA_SONEDE.dbo.STG_Production p
WHERE NOT EXISTS (SELECT 1 FROM dbo.Dim_Source s
                  WHERE s.Type_Source = p.Type_Ressource AND s.Nom_Source = p.Site);

INSERT INTO dbo.Fact_Production (Temps_Key, Source_Key, Volume_Produit_Mm3, Volume_Produit_1000m3)
SELECT t.Temps_Key, s.Source_Key, p.Volume_Produit_Mm3, p.Volume_Produit_1000m3
FROM SA_SONEDE.dbo.STG_Production p
JOIN dbo.Dim_Temps t  ON t.Annee = p.Annee
JOIN dbo.Dim_Source s ON s.Type_Source = p.Type_Ressource AND s.Nom_Source = p.Site;
GO
-- Controle : attendu 486 / 486 / 7
SELECT (SELECT COUNT(*) FROM SA_SONEDE.dbo.STG_Production) AS Stg,
       COUNT(*) AS Fact,
       SUM(CASE WHEN Volume_Produit_Mm3 IS NULL THEN 1 ELSE 0 END) AS Nb_Null
FROM dbo.Fact_Production;