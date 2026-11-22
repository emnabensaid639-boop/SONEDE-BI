 

USE SONEDE_DW;
GO

 
DELETE FROM dbo.Fact_Bilans_Eau_Obj4;
DELETE FROM dbo.Fact_Incidents_Reseau_Obj5;
DELETE FROM dbo.Dim_Temps;
DELETE FROM dbo.Dim_Perimetre_Obj4;
DELETE FROM dbo.Dim_Reseau_Incident_Obj5;
GO

-- 2. Chargement de Dim_Temps
INSERT INTO dbo.Dim_Temps (Annee, Mois_Num, Mois_Libelle)
SELECT DISTINCT
    Annee,
    NULL AS Mois_Num,
    NULL AS Mois_Libelle
FROM (
    SELECT Annee FROM SA_SONEDE.dbo.stg_prod_source WHERE Annee IS NOT NULL
    UNION
    SELECT Annee FROM SA_SONEDE.dbo.stg_dist_tunisie WHERE Annee IS NOT NULL
    UNION
    SELECT Annee FROM SA_SONEDE.dbo.stg_dist_gouvernorat WHERE Annee IS NOT NULL
    UNION
    SELECT Annee FROM SA_SONEDE.dbo.stg_conso_facturee WHERE Annee IS NOT NULL
    UNION
    SELECT annee AS Annee FROM SA_SONEDE.dbo.stg_casses_reparees WHERE annee IS NOT NULL
    UNION
    SELECT Annee FROM SA_SONEDE.dbo.stg_fuites_reparees WHERE Annee IS NOT NULL
) AS AllYears
ORDER BY Annee;
GO

 
INSERT INTO dbo.Dim_Perimetre_Obj4 (Type_Entite, Libelle)
VALUES
    ('National', 'Ensemble Tunisie'),
    ('Source_Prod', 'Toutes Sources Production');

INSERT INTO dbo.Dim_Perimetre_Obj4 (Type_Entite, Libelle)
SELECT DISTINCT
    'Gouvernorat',
    LTRIM(RTRIM(Gouvernorat))
FROM SA_SONEDE.dbo.stg_dist_gouvernorat
WHERE Gouvernorat IS NOT NULL AND LTRIM(RTRIM(Gouvernorat)) <> '';

INSERT INTO dbo.Dim_Perimetre_Obj4 (Type_Entite, Libelle)
SELECT DISTINCT
    'Secteur',
    LTRIM(RTRIM(Secteur))
FROM SA_SONEDE.dbo.stg_conso_facturee
WHERE Secteur IS NOT NULL AND LTRIM(RTRIM(Secteur)) <> '';
GO

 
INSERT INTO dbo.Dim_Reseau_Incident_Obj5 (Type_Reseau, Type_Incident, Categorie_Casse)
VALUES
    ('Adduction', 'Casse', 'Spontanee'),
    ('Adduction', 'Casse', 'Travaux_Tiers'),
    ('Distribution', 'Casse', 'Spontanee'),
    ('Distribution', 'Casse', 'Travaux_Tiers'),
    ('Adduction', 'Fuite', NULL),
    ('Distribution', 'Fuite', NULL),
    ('Branchements', 'Fuite', NULL);
GO
 
WITH Prod_Annuel AS (
    SELECT
        Annee,
        SUM(ISNULL(Volume_produit_million_m3, 0)) * 1000.0 AS Prod_1000m3
    FROM SA_SONEDE.dbo.stg_prod_source
    GROUP BY Annee
),
Dist_Annuel AS (
    SELECT
        Annee,
        SUM(ISNULL(Volume_distribue_1000m3, 0)) AS Dist_1000m3
    FROM SA_SONEDE.dbo.stg_dist_tunisie
    GROUP BY Annee
),
Conso_Annuel AS (
    SELECT
        Annee,
        SUM(ISNULL(TRY_CAST(Conso_facturee_1000m3 AS FLOAT), 0)) AS Fact_1000m3
    FROM SA_SONEDE.dbo.stg_conso_facturee
    GROUP BY Annee
),
Annees_Communes AS (
    SELECT Annee FROM Prod_Annuel
    UNION
    SELECT Annee FROM Dist_Annuel
    UNION
    SELECT Annee FROM Conso_Annuel
)
INSERT INTO dbo.Fact_Bilans_Eau_Obj4 (
    Temps_Key,
    Perimetre_Key,
    Volume_Produit_1000m3,
    Volume_Distribue_1000m3,
    Volume_Facture_1000m3,
    Volume_Non_Facture_1000m3,
    Taux_Rendement_Pct
)
SELECT
    dt.Temps_Key,
    dp.Perimetre_Key,
    pa.Prod_1000m3,
    da.Dist_1000m3,
    ca.Fact_1000m3,
    CASE
        WHEN da.Dist_1000m3 IS NOT NULL AND ca.Fact_1000m3 IS NOT NULL
        THEN da.Dist_1000m3 - ca.Fact_1000m3
        ELSE NULL
    END AS Volume_Non_Facture_1000m3,
    CASE
        WHEN da.Dist_1000m3 IS NOT NULL AND da.Dist_1000m3 <> 0 AND ca.Fact_1000m3 IS NOT NULL
        THEN (ca.Fact_1000m3 / da.Dist_1000m3) * 100.0
        ELSE NULL
    END AS Taux_Rendement_Pct
FROM Annees_Communes ac
INNER JOIN dbo.Dim_Temps dt
    ON dt.Annee = ac.Annee AND dt.Mois_Num IS NULL
CROSS JOIN dbo.Dim_Perimetre_Obj4 dp
LEFT JOIN Prod_Annuel pa ON pa.Annee = ac.Annee
LEFT JOIN Dist_Annuel da ON da.Annee = ac.Annee
LEFT JOIN Conso_Annuel ca ON ca.Annee = ac.Annee
WHERE dp.Type_Entite = 'National' AND dp.Libelle = 'Ensemble Tunisie';
GO
 
INSERT INTO dbo.Fact_Incidents_Reseau_Obj5 (Temps_Key, Reseau_Incident_Key, Nombre_Incidents)
SELECT dt.Temps_Key, dr.Reseau_Incident_Key, ISNULL(TRY_CAST(c.adduction_casses_spontannees AS INT), 0)
FROM SA_SONEDE.dbo.stg_casses_reparees c
INNER JOIN dbo.Dim_Temps dt ON dt.Annee = c.annee AND dt.Mois_Num IS NULL
INNER JOIN dbo.Dim_Reseau_Incident_Obj5 dr
    ON dr.Type_Reseau = 'Adduction' AND dr.Type_Incident = 'Casse' AND dr.Categorie_Casse = 'Spontanee'

UNION ALL

SELECT dt.Temps_Key, dr.Reseau_Incident_Key, ISNULL(TRY_CAST(c.adduction_casses_provoquees AS INT), 0)
FROM SA_SONEDE.dbo.stg_casses_reparees c
INNER JOIN dbo.Dim_Temps dt ON dt.Annee = c.annee AND dt.Mois_Num IS NULL
INNER JOIN dbo.Dim_Reseau_Incident_Obj5 dr
    ON dr.Type_Reseau = 'Adduction' AND dr.Type_Incident = 'Casse' AND dr.Categorie_Casse = 'Travaux_Tiers'

UNION ALL

SELECT dt.Temps_Key, dr.Reseau_Incident_Key, ISNULL(TRY_CAST(c.distribution_casses_spontannees AS INT), 0)
FROM SA_SONEDE.dbo.stg_casses_reparees c
INNER JOIN dbo.Dim_Temps dt ON dt.Annee = c.annee AND dt.Mois_Num IS NULL
INNER JOIN dbo.Dim_Reseau_Incident_Obj5 dr
    ON dr.Type_Reseau = 'Distribution' AND dr.Type_Incident = 'Casse' AND dr.Categorie_Casse = 'Spontanee'

UNION ALL

SELECT dt.Temps_Key, dr.Reseau_Incident_Key, ISNULL(TRY_CAST(c.distribution_casses_provoquees AS INT), 0)
FROM SA_SONEDE.dbo.stg_casses_reparees c
INNER JOIN dbo.Dim_Temps dt ON dt.Annee = c.annee AND dt.Mois_Num IS NULL
INNER JOIN dbo.Dim_Reseau_Incident_Obj5 dr
    ON dr.Type_Reseau = 'Distribution' AND dr.Type_Incident = 'Casse' AND dr.Categorie_Casse = 'Travaux_Tiers'

UNION ALL

SELECT dt.Temps_Key, dr.Reseau_Incident_Key, ISNULL(TRY_CAST(f.Adduction AS INT), 0)
FROM SA_SONEDE.dbo.stg_fuites_reparees f
INNER JOIN dbo.Dim_Temps dt ON dt.Annee = f.Annee AND dt.Mois_Num IS NULL
INNER JOIN dbo.Dim_Reseau_Incident_Obj5 dr
    ON dr.Type_Reseau = 'Adduction' AND dr.Type_Incident = 'Fuite' AND dr.Categorie_Casse IS NULL

UNION ALL

SELECT dt.Temps_Key, dr.Reseau_Incident_Key, ISNULL(TRY_CAST(f.Distribution AS INT), 0)
FROM SA_SONEDE.dbo.stg_fuites_reparees f
INNER JOIN dbo.Dim_Temps dt ON dt.Annee = f.Annee AND dt.Mois_Num IS NULL
INNER JOIN dbo.Dim_Reseau_Incident_Obj5 dr
    ON dr.Type_Reseau = 'Distribution' AND dr.Type_Incident = 'Fuite' AND dr.Categorie_Casse IS NULL

UNION ALL

SELECT dt.Temps_Key, dr.Reseau_Incident_Key, ISNULL(TRY_CAST(f.Branchement AS INT), 0)
FROM SA_SONEDE.dbo.stg_fuites_reparees f
INNER JOIN dbo.Dim_Temps dt ON dt.Annee = f.Annee AND dt.Mois_Num IS NULL
INNER JOIN dbo.Dim_Reseau_Incident_Obj5 dr
    ON dr.Type_Reseau = 'Branchements' AND dr.Type_Incident = 'Fuite' AND dr.Categorie_Casse IS NULL;
GO
 
SELECT
    dt.Annee,
    MAX(fb.Volume_Produit_1000m3) AS Prod_1000m3,
    MAX(fb.Volume_Distribue_1000m3) AS Dist_1000m3,
    MAX(fb.Volume_Facture_1000m3) AS Fact_1000m3,
    MAX(fb.Volume_Non_Facture_1000m3) AS KPI_Eau_Non_Facturee_1000m3,
    ROUND(MAX(fb.Taux_Rendement_Pct), 2) AS KPI_Taux_Rendement_Pct
FROM dbo.Fact_Bilans_Eau_Obj4 fb
INNER JOIN dbo.Dim_Temps dt ON dt.Temps_Key = fb.Temps_Key
GROUP BY dt.Annee
ORDER BY dt.Annee;

 
SELECT
    dt.Annee,
    SUM(fi.Nombre_Incidents) AS KPI_Total_Incidents_Repares,
    SUM(CASE WHEN dr.Type_Incident = 'Casse' THEN fi.Nombre_Incidents ELSE 0 END) AS Total_Casses,
    SUM(CASE WHEN dr.Type_Incident = 'Fuite' THEN fi.Nombre_Incidents ELSE 0 END) AS Total_Fuites,
    ROUND(
        CASE
            WHEN SUM(CASE WHEN dr.Type_Incident = 'Casse' THEN fi.Nombre_Incidents ELSE 0 END) = 0 THEN 0
            ELSE (
                CAST(SUM(CASE WHEN dr.Type_Incident = 'Casse' AND dr.Categorie_Casse = 'Spontanee' THEN fi.Nombre_Incidents ELSE 0 END) AS FLOAT)
                / SUM(CASE WHEN dr.Type_Incident = 'Casse' THEN fi.Nombre_Incidents ELSE 0 END)
            ) * 100.0
        END
    , 2) AS KPI_Part_Casses_Spontanees_Pct
FROM dbo.Fact_Incidents_Reseau_Obj5 fi
INNER JOIN dbo.Dim_Temps dt ON dt.Temps_Key = fi.Temps_Key
INNER JOIN dbo.Dim_Reseau_Incident_Obj5 dr ON dr.Reseau_Incident_Key = fi.Reseau_Incident_Key
GROUP BY dt.Annee
ORDER BY dt.Annee;
GO
 