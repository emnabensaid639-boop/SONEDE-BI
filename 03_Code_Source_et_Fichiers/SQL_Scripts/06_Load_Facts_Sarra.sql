/* ============================================================
   Projet SONEDE BI - Chargement des 3 faits restants - Sarra
   Source : staging SA_SONEDE. Cles substituees resolues par
   jointure sur les dimensions (Dim_Temps, Dim_District,
   Dim_Territoire, Dim_Milieu).
   Peut etre relance : les 3 tables sont videes puis rechargees.
   A coller aussi dans une tache SQL du package P3.
   Attendu : Fact_Distribution_Terr 1800, Fact_Desserte_Terr 672,
   Fact_Desserte_Nat 48.
   ============================================================ */
USE SONEDE_DW;
GO

DELETE FROM dbo.Fact_Distribution_Terr;
DELETE FROM dbo.Fact_Desserte_Terr;
DELETE FROM dbo.Fact_Desserte_Nat;

/* 1) Distribution par district (unpivot des 12 mois par CROSS APPLY) */
INSERT INTO dbo.Fact_Distribution_Terr (Temps_Key, District_Key, Volume_Distribue_1000m3)
SELECT t.Temps_Key, d.District_Key, s.Volume
FROM (
    SELECT TRY_CAST(TRY_CAST(LTRIM(RTRIM(g.Annee)) AS FLOAT) AS INT) AS Annee,
           m.Mois_Num,
           LTRIM(RTRIM(g.Gouvernorat)) AS Nom_District,
           TRY_CAST(REPLACE(LTRIM(RTRIM(m.Valeur)), ',', '.') AS DECIMAL(18,3)) AS Volume
    FROM SA_SONEDE.dbo.SA_Distribution_Gouv g
    CROSS APPLY (VALUES (1,g.Janvier),(2,g.Fevrier),(3,g.Mars),(4,g.Avril),(5,g.Mai),(6,g.Juin),
                        (7,g.Juillet),(8,g.Aout),(9,g.Septembre),(10,g.Octobre),(11,g.Novembre),(12,g.Decembre)
                ) AS m(Mois_Num, Valeur)
    WHERE g.Gouvernorat NOT LIKE '%Coefficient%'
) s
JOIN dbo.Dim_Temps t    ON t.Annee = s.Annee AND t.Mois_Num = s.Mois_Num
JOIN dbo.Dim_District d ON d.Nom_District = s.Nom_District
WHERE s.Volume IS NOT NULL;

/* 2) Desserte par gouvernorat et par milieu (5 types -> 3 mesures) */
INSERT INTO dbo.Fact_Desserte_Terr (Temps_Key, Territoire_Key, Milieu_Key,
                                    Pop_Effectif_Milliers, Pop_Desservie_SONEDE_Milliers, Pop_Desservie_GR_Milliers)
SELECT t.Temps_Key, g.Territoire_Key, m.Milieu_Key, x.Eff, x.Son, x.GR
FROM (
    SELECT Annee, Nom_Gouvernorat, Nom_Milieu,
           MAX(CASE WHEN Mesure = 'EFF' THEN Val END) AS Eff,
           MAX(CASE WHEN Mesure = 'SON' THEN Val END) AS Son,
           MAX(CASE WHEN Mesure = 'GR'  THEN Val END) AS GR
    FROM (
        SELECT TRY_CAST(TRY_CAST(LTRIM(RTRIM(Annee)) AS FLOAT) AS INT) AS Annee,
               LTRIM(RTRIM(Gouvernorat)) AS Nom_Gouvernorat,
               CASE WHEN Type_Population LIKE '%non%' THEN 'Non communal' ELSE 'Communal' END AS Nom_Milieu,
               CASE WHEN Type_Population LIKE 'Effectif%' THEN 'EFF'
                    WHEN Type_Population LIKE '%genie%'   THEN 'GR'
                    ELSE 'SON' END AS Mesure,
               TRY_CAST(REPLACE(LTRIM(RTRIM(Population_Milliers)), ',', '.') AS DECIMAL(18,3)) AS Val
        FROM SA_SONEDE.dbo.SA_Desserte_Gouv
    ) y
    GROUP BY Annee, Nom_Gouvernorat, Nom_Milieu
) x
JOIN dbo.Dim_Temps t       ON t.Annee = x.Annee AND t.Mois_Num = 12
JOIN dbo.Dim_Territoire g  ON g.Nom_Gouvernorat = x.Nom_Gouvernorat
JOIN dbo.Dim_Milieu m      ON m.Nom_Milieu = x.Nom_Milieu;

/* 3) Desserte nationale par milieu */
INSERT INTO dbo.Fact_Desserte_Nat (Temps_Key, Milieu_Key,
                                   Pop_Effectif_Milliers, Pop_Desservie_SONEDE_Milliers, Pop_Desservie_GR_Milliers)
SELECT t.Temps_Key, m.Milieu_Key, v.Eff, v.Son, v.GR
FROM (
    SELECT TRY_CAST(TRY_CAST(LTRIM(RTRIM(Annee)) AS FLOAT) AS INT) AS Annee,
           TRY_CAST(REPLACE(LTRIM(RTRIM(Effectif_Communal)), ',', '.') AS DECIMAL(18,3)) AS EC,
           TRY_CAST(REPLACE(LTRIM(RTRIM(Effectif_NonCommunal)), ',', '.') AS DECIMAL(18,3)) AS ENC,
           TRY_CAST(REPLACE(LTRIM(RTRIM(Desservie_Communal_SONEDE)), ',', '.') AS DECIMAL(18,3)) AS DC,
           TRY_CAST(REPLACE(LTRIM(RTRIM(Desservie_NonCommunal_SONEDE)), ',', '.') AS DECIMAL(18,3)) AS DNC,
           TRY_CAST(REPLACE(LTRIM(RTRIM(Desservie_NonCommunal_GR)), ',', '.') AS DECIMAL(18,3)) AS DGR
    FROM SA_SONEDE.dbo.SA_Desserte_Globale
) s
CROSS APPLY (VALUES ('Communal',     s.EC,  s.DC,  CAST(NULL AS DECIMAL(18,3))),
                    ('Non communal', s.ENC, s.DNC, s.DGR)) v(Nom_Milieu, Eff, Son, GR)
JOIN dbo.Dim_Temps t  ON t.Annee = s.Annee AND t.Mois_Num = 12
JOIN dbo.Dim_Milieu m ON m.Nom_Milieu = v.Nom_Milieu;
GO

/* Verification */
SELECT 'Fact_Distribution_Nat'  AS Table_Nom, COUNT(*) AS Nb FROM dbo.Fact_Distribution_Nat
UNION ALL SELECT 'Fact_Distribution_Terr', COUNT(*) FROM dbo.Fact_Distribution_Terr
UNION ALL SELECT 'Fact_Desserte_Terr',     COUNT(*) FROM dbo.Fact_Desserte_Terr
UNION ALL SELECT 'Fact_Desserte_Nat',      COUNT(*) FROM dbo.Fact_Desserte_Nat;

SELECT t.Annee, ROUND(100.0 * f.Pop_Desservie_SONEDE_Milliers / f.Pop_Effectif_Milliers, 1) AS Taux_SONEDE_NonCommunal
FROM dbo.Fact_Desserte_Nat f
JOIN dbo.Dim_Temps t  ON t.Temps_Key = f.Temps_Key
JOIN dbo.Dim_Milieu m ON m.Milieu_Key = f.Milieu_Key
WHERE m.Nom_Milieu = 'Non communal' AND t.Annee IN (2010, 2023);
GO
