/* =====================================================================
   07_Reconciliation_Details.sql  -  Tableaux de detail pour le rapport
   Executer les requetes UNE PAR UNE (selectionner, puis F5).
   Base active : SONEDE_DW
   ===================================================================== */
USE SONEDE_DW;

/* ---- D1. Reserve par mois : somme des 36 barrages (entrepot) vs TOTAL du fichier (24 lignes) ---- */
SELECT  t.Date_Complete AS Date_Situation,
        s.Reserve                      AS Total_Fichier_Mm3,
        f.Somme                        AS Somme_Entrepot_Mm3,
        f.Somme - s.Reserve            AS Ecart_Mm3
FROM   (SELECT Temps_Key, SUM(Reserve_Mm3) AS Somme FROM dbo.Fact_Situation_Barrage GROUP BY Temps_Key) f
JOIN   (SELECT CAST(PARSENAME(x.s, 1) AS INT) * 10000 + CAST(PARSENAME(x.s, 2) AS INT) * 100 + CAST(PARSENAME(x.s, 3) AS INT) AS Temps_Key,
               SA_SONEDE.dbo.fn_Nombre(b.Reserve) AS Reserve
        FROM SA_SONEDE.dbo.SA_Barrage b
        CROSS APPLY (SELECT REPLACE(REPLACE(REPLACE(UPPER(b.Source_Fichier), 'BARRAGES-', ''), '.PDF', ''), '-', '.') AS s) x
        WHERE UPPER(LTRIM(RTRIM(b.Barrage))) = 'TOTAL') s ON s.Temps_Key = f.Temps_Key
JOIN    dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key
ORDER BY t.Date_Complete;

/* ---- D2. Production totale par annee : fichier par source vs fichier par pole (anomalie connue du jeu de donnees) ---- */
SELECT  t.Annee,
        s.Total_Source   AS Total_par_source_Mm3,
        p.Total_Pole     AS Total_par_pole_Mm3,
        p.Total_Pole - s.Total_Source AS Ecart_Mm3,
        CAST((p.Total_Pole - s.Total_Source) / NULLIF(s.Total_Source, 0) * 100 AS DECIMAL(6,2)) AS Ecart_Pct
FROM   (SELECT Temps_Key, SUM(Volume_Produit_Mm3) AS Total_Source FROM dbo.Fact_Production_Source GROUP BY Temps_Key) s
JOIN   (SELECT Temps_Key, SUM(Production_Mm3)     AS Total_Pole   FROM dbo.Fact_Production_Pole   GROUP BY Temps_Key) p ON p.Temps_Key = s.Temps_Key
JOIN    dbo.Dim_Temps t ON t.Temps_Key = s.Temps_Key
ORDER BY t.Annee;

/* ---- D3. Les 10 plus gros ecarts entre le taux du fichier et le taux recalcule (reserve / capacite) ---- */
SELECT TOP 10
        t.Date_Complete AS Date_Situation, d.Nom_Barrage,
        f.Reserve_Mm3, f.Capacite_Mm3, f.Taux_Source_Pct,
        CAST(f.Reserve_Mm3 / NULLIF(f.Capacite_Mm3, 0) * 100 AS DECIMAL(6,2)) AS Taux_Recalcule_Pct,
        CAST(ABS(f.Reserve_Mm3 / NULLIF(f.Capacite_Mm3, 0) * 100 - f.Taux_Source_Pct) AS DECIMAL(6,2)) AS Ecart_Points
FROM    dbo.Fact_Situation_Barrage f
JOIN    dbo.Dim_Barrage d ON d.Barrage_Key = f.Barrage_Key
JOIN    dbo.Dim_Temps  t ON t.Temps_Key   = f.Temps_Key
WHERE   f.Capacite_Mm3 > 0 AND f.Taux_Source_Pct IS NOT NULL AND f.Reserve_Mm3 IS NOT NULL
ORDER BY ABS(f.Reserve_Mm3 / NULLIF(f.Capacite_Mm3, 0) * 100 - f.Taux_Source_Pct) DESC;

/* ---- D4. Volumes de production non renseignes (NULL) ---- */
SELECT  t.Annee, s.Type_Source, s.Nom_Source
FROM    dbo.Fact_Production_Source f
JOIN    dbo.Dim_Source s ON s.Source_Key = f.Source_Key
JOIN    dbo.Dim_Temps  t ON t.Temps_Key  = f.Temps_Key
WHERE   f.Volume_Produit_Mm3 IS NULL
ORDER BY s.Nom_Source, t.Annee;

/* ---- D5. Barrages sans capacite ---- */
SELECT Nom_Barrage, Region, Capacite_Nominale_Mm3, Source_Capacite
FROM   dbo.Dim_Barrage
WHERE  Capacite_Nominale_Mm3 IS NULL;

