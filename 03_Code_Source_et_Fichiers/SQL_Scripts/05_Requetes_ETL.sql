/* =====================================================================
   05_Requetes_ETL.sql  -  Requetes utilisees comme SOURCES dans les Data Flow SSIS
   Chaque requete se TESTE d'abord dans SSMS (base SA_SONEDE) : comparer au nombre attendu.
   ===================================================================== */
USE SA_SONEDE;
GO

/* ---------- E1 : Dim_Barrage  (attendu : 36 lignes ; Nord 22 / Centre 8 / Cap-Bon 6) ---------- */
WITH b AS (
    SELECT  Source_Fichier,
            UPPER(LTRIM(RTRIM(Barrage))) AS Nom,
            CAST(Ligne_Source AS INT)    AS L,
            LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(REPLACE(Barrage_Arabe,
                 NCHAR(8235), N''), NCHAR(8236), N''), NCHAR(8207), N''), NCHAR(8206), N''))) AS Arabe
    FROM dbo.SA_Barrage
), r AS (
    SELECT *,
        MAX(CASE WHEN REPLACE(Nom, ' ', '') = 'S/TNORD'   THEN L END) OVER (PARTITION BY Source_Fichier) AS L_Nord,
        MAX(CASE WHEN REPLACE(Nom, ' ', '') = 'S/TCENTRE' THEN L END) OVER (PARTITION BY Source_Fichier) AS L_Centre
    FROM b
)
SELECT  CAST(Nom AS NVARCHAR(100)) AS Nom_Barrage,
        CAST(MAX(Arabe) AS NVARCHAR(100)) AS Nom_Arabe,
        CAST(MAX(CASE WHEN L < L_Nord THEN N'Nord' WHEN L < L_Centre THEN N'Centre' ELSE N'Cap-Bon' END) AS NVARCHAR(20)) AS Region
FROM r
WHERE REPLACE(Nom, ' ', '') NOT IN ('TOTAL', 'S/TNORD', 'S/TCENTRE', 'S/TCAP-BON')
GROUP BY Nom;
GO

/* ---------- E1b : capacite provisoire (a executer dans SONEDE_DW, apres chargement de Dim_Barrage) ----------
USE SONEDE_DW;
WITH c AS (
    SELECT UPPER(LTRIM(RTRIM(Barrage))) AS Nom,
           SA_SONEDE.dbo.fn_Nombre(Taux_Remplissage) AS Taux,
           SA_SONEDE.dbo.fn_Nombre(Reserve) / NULLIF(SA_SONEDE.dbo.fn_Nombre(Taux_Remplissage), 0) * 100 AS Cap
    FROM SA_SONEDE.dbo.SA_Barrage
    WHERE REPLACE(UPPER(LTRIM(RTRIM(Barrage))), ' ', '') NOT IN ('TOTAL','S/TNORD','S/TCENTRE','S/TCAP-BON')
), m AS (
    SELECT DISTINCT Nom, PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Cap) OVER (PARTITION BY Nom) AS Cap_Med
    FROM c WHERE Taux >= 5
)
UPDATE d
SET    Capacite_Nominale_Mm3 = CAST(m.Cap_Med AS DECIMAL(18,3)),
       Source_Capacite       = N'Derivee (stock/taux)'
FROM   dbo.Dim_Barrage d JOIN m ON m.Nom = d.Nom_Barrage
WHERE  d.Source_Capacite IS NULL OR d.Source_Capacite LIKE N'Derivee%';
*/

/* ---------- E2.0 : verifier les types de source AVANT de charger Dim_Source ---------- */
SELECT LTRIM(RTRIM(LEFT(Source, CHARINDEX('-', Source) - 1))) AS Type_Source, COUNT(DISTINCT Source) AS Nb_Sources
FROM dbo.SA_Production_Source WHERE CHARINDEX('-', Source) > 0
GROUP BY LTRIM(RTRIM(LEFT(Source, CHARINDEX('-', Source) - 1)));
GO

/* ---------- E2 : Dim_Source  (attendu : 27 lignes) ---------- */
SELECT  Type_Source, Nom_Source,
        CAST(CASE WHEN Type_Source LIKE N'%trait%'  THEN N'Surface (traitee)'
                  WHEN Type_Source LIKE N'%souterr%' THEN N'Souterraine'
                  WHEN Type_Source LIKE N'%dessal%' THEN N'Dessalement'
                  WHEN Type_Source LIKE N'%ferini%' OR Type_Source LIKE N'%ferris%' THEN N'Deferrisation'
                  ELSE N'A classer' END AS NVARCHAR(30)) AS Categorie_Ressource
FROM (
    SELECT DISTINCT
        CAST(LTRIM(RTRIM(LEFT(Source, CHARINDEX('-', Source) - 1))) AS NVARCHAR(50))          AS Type_Source,
        CAST(LTRIM(RTRIM(SUBSTRING(Source, CHARINDEX('-', Source) + 1, 150))) AS NVARCHAR(100)) AS Nom_Source
    FROM dbo.SA_Production_Source
    WHERE CHARINDEX('-', Source) > 0
) t;
GO

/* ---------- E3 : Dim_Pole  (attendu : 7 lignes) ---------- */
SELECT DISTINCT CAST(LTRIM(RTRIM(Pole_Production)) AS NVARCHAR(100)) AS Nom_Pole
FROM dbo.SA_Production_Pole
WHERE UPPER(LTRIM(RTRIM(Pole_Production))) <> 'TOTAL';
GO

/* ---------- E4 : Fact_Situation_Barrage  (attendu : 864 lignes) ---------- */
SELECT  CAST(PARSENAME(x.s, 1) AS INT) * 10000 + CAST(PARSENAME(x.s, 2) AS INT) * 100 + CAST(PARSENAME(x.s, 3) AS INT) AS Temps_Key,
        CAST(UPPER(LTRIM(RTRIM(b.Barrage))) AS NVARCHAR(100))     AS Nom_Barrage,
        CAST(dbo.fn_Nombre(b.Reserve)         AS DECIMAL(18,3))   AS Reserve_Mm3,
        CAST(dbo.fn_Nombre(b.Reserve_N1)      AS DECIMAL(18,3))   AS Reserve_N1_Mm3,
        CAST(dbo.fn_Nombre(b.Taux_Remplissage) AS DECIMAL(6,2))   AS Taux_Source_Pct,
        CAST(dbo.fn_Nombre(b.Apports_Mois)    AS DECIMAL(18,3))   AS Apports_Mois_Mm3,
        CAST(dbo.fn_Nombre(b.Apports_Cumules) AS DECIMAL(18,3))   AS Apports_Cumules_Mm3
FROM dbo.SA_Barrage b
CROSS APPLY (SELECT REPLACE(REPLACE(REPLACE(UPPER(b.Source_Fichier), 'BARRAGES-', ''), '.PDF', ''), '-', '.') AS s) x
WHERE REPLACE(UPPER(LTRIM(RTRIM(b.Barrage))), ' ', '') NOT IN ('TOTAL', 'S/TNORD', 'S/TCENTRE', 'S/TCAP-BON');
GO

/* ---------- E5 : Fact_Production_Source  (attendu : 486 lignes) ---------- */
SELECT  CAST(dbo.fn_Nombre(Annee) AS INT) * 10000 + 101 AS Temps_Key,
        CAST(LTRIM(RTRIM(LEFT(Source, CHARINDEX('-', Source) - 1))) AS NVARCHAR(50))          AS Type_Source,
        CAST(LTRIM(RTRIM(SUBSTRING(Source, CHARINDEX('-', Source) + 1, 150))) AS NVARCHAR(100)) AS Nom_Source,
        CAST(dbo.fn_Nombre(Volume_produit_million_m3) AS DECIMAL(18,5)) AS Volume_Produit_Mm3
FROM dbo.SA_Production_Source
WHERE CHARINDEX('-', Source) > 0;
GO

/* ---------- E6 : Fact_Production_Pole  (attendu : 56 lignes) ---------- */
SELECT  CAST(dbo.fn_Nombre(Annee) AS INT) * 10000 + 101 AS Temps_Key,
        CAST(LTRIM(RTRIM(Pole_Production)) AS NVARCHAR(100)) AS Nom_Pole,
        CAST(dbo.fn_Nombre(Production_Mm3) AS DECIMAL(18,6)) AS Production_Mm3
FROM dbo.SA_Production_Pole
WHERE UPPER(LTRIM(RTRIM(Pole_Production))) <> 'TOTAL';
GO
