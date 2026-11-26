²/* =====================================================================
   06_Reconciliation.sql  -  Phase F : controle staging -> entrepot (SONEDE_DW)
   A executer EN UNE FOIS (F5, sans rien selectionner), apres un chargement complet.
   Resultat : UN tableau Controle / Attendu / Obtenu / Statut  (a joindre au rapport).
   ===================================================================== */
USE SONEDE_DW;

/* ---------- Preparation : staging barrages nettoye (table temporaire) ---------- */
IF OBJECT_ID('tempdb..#stg') IS NOT NULL DROP TABLE #stg;
SELECT  CAST(PARSENAME(x.s, 1) AS INT) * 10000 + CAST(PARSENAME(x.s, 2) AS INT) * 100 + CAST(PARSENAME(x.s, 3) AS INT) AS Temps_Key,
        UPPER(LTRIM(RTRIM(b.Barrage)))                      AS Nom,
        REPLACE(UPPER(LTRIM(RTRIM(b.Barrage))), ' ', '')    AS Cle,
        SA_SONEDE.dbo.fn_Nombre(b.Reserve)                  AS Reserve
INTO    #stg
FROM    SA_SONEDE.dbo.SA_Barrage b
CROSS APPLY (SELECT REPLACE(REPLACE(REPLACE(UPPER(b.Source_Fichier), 'BARRAGES-', ''), '.PDF', ''), '-', '.') AS s) x;

IF OBJECT_ID('tempdb..#ctl') IS NOT NULL DROP TABLE #ctl;
CREATE TABLE #ctl (
    Id        INT IDENTITY(1,1),
    Controle  NVARCHAR(100),
    Attendu   NVARCHAR(60),
    Obtenu    DECIMAL(18,6),
    Statut    VARCHAR(10)
);

/* ---------- 1. Nombres de lignes : entrepot = staging (hors agregats) ---------- */
INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Fact_Situation_Barrage = staging hors sous-totaux/TOTAL', CAST(s.n AS NVARCHAR(30)), d.n, CASE WHEN d.n = s.n THEN 'OK' ELSE 'ECART' END
FROM (SELECT COUNT(*) AS n FROM #stg WHERE Cle NOT IN ('TOTAL','S/TNORD','S/TCENTRE','S/TCAP-BON')) s
CROSS JOIN (SELECT COUNT(*) AS n FROM dbo.Fact_Situation_Barrage) d;

INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Fact_Production_Source = staging', CAST(s.n AS NVARCHAR(30)), d.n, CASE WHEN d.n = s.n THEN 'OK' ELSE 'ECART' END
FROM (SELECT COUNT(*) AS n FROM SA_SONEDE.dbo.SA_Production_Source) s
CROSS JOIN (SELECT COUNT(*) AS n FROM dbo.Fact_Production_Source) d;

INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Fact_Production_Pole = staging hors TOTAL', CAST(s.n AS NVARCHAR(30)), d.n, CASE WHEN d.n = s.n THEN 'OK' ELSE 'ECART' END
FROM (SELECT COUNT(*) AS n FROM SA_SONEDE.dbo.SA_Production_Pole WHERE UPPER(LTRIM(RTRIM(Pole_Production))) <> 'TOTAL') s
CROSS JOIN (SELECT COUNT(*) AS n FROM dbo.Fact_Production_Pole) d;

INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Dim_Barrage = barrages distincts du staging', CAST(s.n AS NVARCHAR(30)), d.n, CASE WHEN d.n = s.n THEN 'OK' ELSE 'ECART' END
FROM (SELECT COUNT(DISTINCT Nom) AS n FROM #stg WHERE Cle NOT IN ('TOTAL','S/TNORD','S/TCENTRE','S/TCAP-BON')) s
CROSS JOIN (SELECT COUNT(*) AS n FROM dbo.Dim_Barrage) d;

INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Dim_Source = sources distinctes du staging', CAST(s.n AS NVARCHAR(30)), d.n, CASE WHEN d.n = s.n THEN 'OK' ELSE 'ECART' END
FROM (SELECT COUNT(*) AS n FROM (SELECT DISTINCT
             LTRIM(RTRIM(LEFT(Source, CHARINDEX('-', Source) - 1))) AS t,
             LTRIM(RTRIM(SUBSTRING(Source, CHARINDEX('-', Source) + 1, 150))) AS nm
      FROM SA_SONEDE.dbo.SA_Production_Source WHERE CHARINDEX('-', Source) > 0) q) s
CROSS JOIN (SELECT COUNT(*) AS n FROM dbo.Dim_Source) d;

INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Dim_Pole = poles distincts du staging (hors TOTAL)', CAST(s.n AS NVARCHAR(30)), d.n, CASE WHEN d.n = s.n THEN 'OK' ELSE 'ECART' END
FROM (SELECT COUNT(DISTINCT LTRIM(RTRIM(Pole_Production))) AS n FROM SA_SONEDE.dbo.SA_Production_Pole WHERE UPPER(LTRIM(RTRIM(Pole_Production))) <> 'TOTAL') s
CROSS JOIN (SELECT COUNT(*) AS n FROM dbo.Dim_Pole) d;

/* ---------- 2. Sommes : barrages (reserve, Mm3) ---------- */
INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Mois compares : somme des barrages vs TOTAL du fichier', N'24', v, CASE WHEN v = 24 THEN 'OK' ELSE 'ECART' END
FROM (SELECT CAST(COUNT(*) AS DECIMAL(18,6)) AS v
      FROM (SELECT Temps_Key, SUM(Reserve_Mm3) AS Somme FROM dbo.Fact_Situation_Barrage GROUP BY Temps_Key) f
      JOIN #stg t ON t.Temps_Key = f.Temps_Key AND t.Cle = 'TOTAL') q;

INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Ecart max reserve : somme des barrages vs TOTAL (Mm3)', N'<= 0,005 (arrondis)', v, CASE WHEN v <= 0.005 THEN 'OK' ELSE 'ECART' END
FROM (SELECT CAST(MAX(ABS(f.Somme - t.Reserve)) AS DECIMAL(18,6)) AS v
      FROM (SELECT Temps_Key, SUM(Reserve_Mm3) AS Somme FROM dbo.Fact_Situation_Barrage GROUP BY Temps_Key) f
      JOIN #stg t ON t.Temps_Key = f.Temps_Key AND t.Cle = 'TOTAL') q;

INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Ecart max reserve par region vs sous-totaux du fichier (Mm3)', N'<= 0,01 (arrondis)', v, CASE WHEN v <= 0.01 THEN 'OK' ELSE 'ECART' END
FROM (SELECT CAST(MAX(ABS(f.Somme - t.Reserve)) AS DECIMAL(18,6)) AS v
      FROM (SELECT fs.Temps_Key, d.Region, SUM(fs.Reserve_Mm3) AS Somme
            FROM dbo.Fact_Situation_Barrage fs JOIN dbo.Dim_Barrage d ON d.Barrage_Key = fs.Barrage_Key
            GROUP BY fs.Temps_Key, d.Region) f
      JOIN #stg t ON t.Temps_Key = f.Temps_Key
                 AND t.Cle = CASE f.Region WHEN 'Nord' THEN 'S/TNORD' WHEN 'Centre' THEN 'S/TCENTRE' WHEN 'Cap-Bon' THEN 'S/TCAP-BON' END) q;

/* ---------- 3. Sommes : production ---------- */
INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Ecart max production par source : entrepot vs staging (Mm3)', N'<= 0,001', v, CASE WHEN v <= 0.001 THEN 'OK' ELSE 'ECART' END
FROM (SELECT CAST(MAX(ABS(f.S - s.S)) AS DECIMAL(18,6)) AS v
      FROM (SELECT Temps_Key, SUM(Volume_Produit_Mm3) AS S FROM dbo.Fact_Production_Source GROUP BY Temps_Key) f
      JOIN (SELECT Temps_Key, SUM(V) AS S
            FROM (SELECT CAST(SA_SONEDE.dbo.fn_Nombre(Annee) AS INT) * 10000 + 101 AS Temps_Key,
                         SA_SONEDE.dbo.fn_Nombre(Volume_produit_million_m3) AS V
                  FROM SA_SONEDE.dbo.SA_Production_Source) z
            GROUP BY Temps_Key) s ON s.Temps_Key = f.Temps_Key) q;

INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Annees comparees : somme des poles vs TOTAL du fichier', N'8', v, CASE WHEN v = 8 THEN 'OK' ELSE 'ECART' END
FROM (SELECT CAST(COUNT(*) AS DECIMAL(18,6)) AS v
      FROM (SELECT Temps_Key, SUM(Production_Mm3) AS S FROM dbo.Fact_Production_Pole GROUP BY Temps_Key) f
      JOIN (SELECT CAST(SA_SONEDE.dbo.fn_Nombre(Annee) AS INT) * 10000 + 101 AS Temps_Key,
                   SA_SONEDE.dbo.fn_Nombre(Production_Mm3) AS V
            FROM SA_SONEDE.dbo.SA_Production_Pole
            WHERE UPPER(LTRIM(RTRIM(Pole_Production))) = 'TOTAL') t ON t.Temps_Key = f.Temps_Key) q;

INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Ecart max production : somme des poles vs TOTAL du fichier (Mm3)', N'<= 0,001', v, CASE WHEN v <= 0.001 THEN 'OK' ELSE 'ECART' END
FROM (SELECT CAST(MAX(ABS(f.S - t.V)) AS DECIMAL(18,6)) AS v
      FROM (SELECT Temps_Key, SUM(Production_Mm3) AS S FROM dbo.Fact_Production_Pole GROUP BY Temps_Key) f
      JOIN (SELECT CAST(SA_SONEDE.dbo.fn_Nombre(Annee) AS INT) * 10000 + 101 AS Temps_Key,
                   SA_SONEDE.dbo.fn_Nombre(Production_Mm3) AS V
            FROM SA_SONEDE.dbo.SA_Production_Pole
            WHERE UPPER(LTRIM(RTRIM(Pole_Production))) = 'TOTAL') t ON t.Temps_Key = f.Temps_Key) q;

/* ---------- 4. Valeurs manquantes : NULL du staging = NULL de l'entrepot ---------- */
INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Volumes de production vides (NULL) : entrepot = staging', CAST(s.n AS NVARCHAR(30)), d.n, CASE WHEN d.n = s.n THEN 'OK' ELSE 'ECART' END
FROM (SELECT COUNT(*) AS n FROM SA_SONEDE.dbo.SA_Production_Source WHERE SA_SONEDE.dbo.fn_Nombre(Volume_produit_million_m3) IS NULL) s
CROSS JOIN (SELECT COUNT(*) AS n FROM dbo.Fact_Production_Source WHERE Volume_Produit_Mm3 IS NULL) d;

/* ---------- 5. Integrite du modele ---------- */
INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Doublons de grain (3 tables de faits)', N'0', v, CASE WHEN v = 0 THEN 'OK' ELSE 'ECART' END
FROM (SELECT CAST(
        (SELECT COUNT(*) FROM (SELECT 1 AS x FROM dbo.Fact_Situation_Barrage GROUP BY Temps_Key, Barrage_Key HAVING COUNT(*) > 1) a)
      + (SELECT COUNT(*) FROM (SELECT 1 AS x FROM dbo.Fact_Production_Source GROUP BY Temps_Key, Source_Key HAVING COUNT(*) > 1) b)
      + (SELECT COUNT(*) FROM (SELECT 1 AS x FROM dbo.Fact_Production_Pole   GROUP BY Temps_Key, Pole_Key   HAVING COUNT(*) > 1) c)
      AS DECIMAL(18,6)) AS v) q;

INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Lignes de faits sans dimension correspondante (orphelines)', N'0', v, CASE WHEN v = 0 THEN 'OK' ELSE 'ECART' END
FROM (SELECT CAST(SUM(n) AS DECIMAL(18,6)) AS v FROM (
        SELECT COUNT(*) AS n FROM dbo.Fact_Situation_Barrage f LEFT JOIN dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key WHERE t.Temps_Key IS NULL
        UNION ALL SELECT COUNT(*) FROM dbo.Fact_Situation_Barrage f LEFT JOIN dbo.Dim_Barrage d ON d.Barrage_Key = f.Barrage_Key WHERE d.Barrage_Key IS NULL
        UNION ALL SELECT COUNT(*) FROM dbo.Fact_Production_Source f LEFT JOIN dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key WHERE t.Temps_Key IS NULL
        UNION ALL SELECT COUNT(*) FROM dbo.Fact_Production_Source f LEFT JOIN dbo.Dim_Source d ON d.Source_Key = f.Source_Key WHERE d.Source_Key IS NULL
        UNION ALL SELECT COUNT(*) FROM dbo.Fact_Production_Pole f LEFT JOIN dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key WHERE t.Temps_Key IS NULL
        UNION ALL SELECT COUNT(*) FROM dbo.Fact_Production_Pole f LEFT JOIN dbo.Dim_Pole d ON d.Pole_Key = f.Pole_Key WHERE d.Pole_Key IS NULL
      ) z) q;

INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Dimensions avec un nombre de lignes de faits anormal (24 mois / 18 ans / 8 ans)', N'0', v, CASE WHEN v = 0 THEN 'OK' ELSE 'ECART' END
FROM (SELECT CAST(
        (SELECT COUNT(*) FROM dbo.Dim_Barrage d WHERE (SELECT COUNT(*) FROM dbo.Fact_Situation_Barrage f WHERE f.Barrage_Key = d.Barrage_Key) <> 24)
      + (SELECT COUNT(*) FROM dbo.Dim_Source  d WHERE (SELECT COUNT(*) FROM dbo.Fact_Production_Source f WHERE f.Source_Key  = d.Source_Key)  <> 18)
      + (SELECT COUNT(*) FROM dbo.Dim_Pole    d WHERE (SELECT COUNT(*) FROM dbo.Fact_Production_Pole   f WHERE f.Pole_Key    = d.Pole_Key)    <> 8)
      AS DECIMAL(18,6)) AS v) q;

INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'Lignes rejetees (Rejet_ETL)', N'0', v, CASE WHEN v = 0 THEN 'OK' ELSE 'ECART' END
FROM (SELECT CAST(COUNT(*) AS DECIMAL(18,6)) AS v FROM dbo.Rejet_ETL) q;

/* ---------- 6. Indicateurs de qualite (information, pas de reussite/echec) ---------- */
INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'INFO : barrages sans capacite (a completer avec ONAGRI)', N'<= 3 (EL BREK, ...)', v, 'INFO'
FROM (SELECT CAST(COUNT(*) AS DECIMAL(18,6)) AS v FROM dbo.Dim_Barrage WHERE Capacite_Nominale_Mm3 IS NULL) q;

INSERT INTO #ctl (Controle, Attendu, Obtenu, Statut)
SELECT N'INFO : lignes dont le taux recalcule differe du taux du fichier de plus de 1 point', N'faible', v, 'INFO'
FROM (SELECT CAST(COUNT(*) AS DECIMAL(18,6)) AS v FROM dbo.Fact_Situation_Barrage
      WHERE Capacite_Mm3 > 0 AND Taux_Source_Pct IS NOT NULL AND Reserve_Mm3 IS NOT NULL
        AND ABS(Reserve_Mm3 / Capacite_Mm3 * 100 - Taux_Source_Pct) > 1) q;

/* ---------- Resultat ---------- */
SELECT Id, Controle, Attendu, Obtenu, Statut FROM #ctl ORDER BY Id;
SELECT SUM(CASE WHEN Statut = 'OK' THEN 1 ELSE 0 END)    AS Controles_OK,
       SUM(CASE WHEN Statut = 'ECART' THEN 1 ELSE 0 END) AS Controles_en_ecart,
       SUM(CASE WHEN Statut = 'INFO' THEN 1 ELSE 0 END)  AS Indicateurs_info
FROM #ctl;
