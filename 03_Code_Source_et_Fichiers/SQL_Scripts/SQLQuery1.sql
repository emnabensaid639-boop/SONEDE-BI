
-- verifue E4
USE SONEDE_DW;
SELECT COUNT(*) AS Nb_Lignes FROM dbo.Fact_Situation_Barrage;   -- 864
SELECT COUNT(*) AS Nb_Rejets FROM dbo.Rejet_ETL;                -- 0
SELECT SUM(Reserve_Mm3) AS Somme_DW FROM dbo.Fact_Situation_Barrage WHERE Temps_Key = 20240901;
SELECT Reserve AS Total_Fichier FROM SA_SONEDE.dbo.SA_Barrage
WHERE Source_Fichier = 'BARRAGES-1-9-2024.pdf' AND Barrage = 'TOTAL';
-- verfie E5
USE SONEDE_DW;
SELECT COUNT(*) AS Nb_Lignes FROM dbo.Fact_Situation_Barrage;            -- 864
SELECT COUNT(*) AS Nb_Rejets FROM dbo.Rejet_ETL;                         -- 0
SELECT SUM(Reserve_Mm3) AS Somme_DW FROM dbo.Fact_Situation_Barrage WHERE Temps_Key = 20240901;
SELECT Reserve AS Total_Fichier FROM SA_SONEDE.dbo.SA_Barrage
WHERE Source_Fichier = 'BARRAGES-1-9-2024.pdf' AND Barrage = 'TOTAL';

SELECT COUNT(*) AS Nb_Lignes FROM dbo.Fact_Production_Source;                                -- 486
SELECT COUNT(*) AS Volumes_Vides FROM dbo.Fact_Production_Source WHERE Volume_Produit_Mm3 IS NULL;  -- 7 (Zarzis 2018-2024)
SELECT SUM(Volume_Produit_Mm3) AS Total_2017 FROM dbo.Fact_Production_Source WHERE Temps_Key = 20170101;  -- environ 680,5

-- verifue E4
USE SONEDE_DW;
SELECT COUNT(*) AS Nb_Lignes FROM dbo.Fact_Situation_Barrage;   -- 864
SELECT COUNT(*) AS Nb_Rejets FROM dbo.Rejet_ETL;                -- 0
SELECT SUM(Reserve_Mm3) AS Somme_DW FROM dbo.Fact_Situation_Barrage WHERE Temps_Key = 20240901;
SELECT Reserve AS Total_Fichier FROM SA_SONEDE.dbo.SA_Barrage
WHERE Source_Fichier = 'BARRAGES-1-9-2024.pdf' AND Barrage = 'TOTAL';
-- verfie E5
USE SONEDE_DW;
SELECT COUNT(*) AS Nb_Lignes FROM dbo.Fact_Situation_Barrage;            -- 864
SELECT COUNT(*) AS Nb_Rejets FROM dbo.Rejet_ETL;                         -- 0
SELECT SUM(Reserve_Mm3) AS Somme_DW FROM dbo.Fact_Situation_Barrage WHERE Temps_Key = 20240901;
SELECT Reserve AS Total_Fichier FROM SA_SONEDE.dbo.SA_Barrage
WHERE Source_Fichier = 'BARRAGES-1-9-2024.pdf' AND Barrage = 'TOTAL';

SELECT COUNT(*) AS Nb_Lignes FROM dbo.Fact_Production_Source;                                -- 486
SELECT COUNT(*) AS Volumes_Vides FROM dbo.Fact_Production_Source WHERE Volume_Produit_Mm3 IS NULL;  -- 7 (Zarzis 2018-2024)
SELECT SUM(Volume_Produit_Mm3) AS Total_2017 FROM dbo.Fact_Production_Source WHERE Temps_Key = 20170101;  -- environ 680,5

-- verifue E4
USE SONEDE_DW;
SELECT COUNT(*) AS Nb_Lignes FROM dbo.Fact_Situation_Barrage;   -- 864
SELECT COUNT(*) AS Nb_Rejets FROM dbo.Rejet_ETL;                -- 0
SELECT SUM(Reserve_Mm3) AS Somme_DW FROM dbo.Fact_Situation_Barrage WHERE Temps_Key = 20240901;
SELECT Reserve AS Total_Fichier FROM SA_SONEDE.dbo.SA_Barrage
WHERE Source_Fichier = 'BARRAGES-1-9-2024.pdf' AND Barrage = 'TOTAL';
-- verfie E5
USE SONEDE_DW;
SELECT COUNT(*) AS Nb_Lignes FROM dbo.Fact_Situation_Barrage;            -- 864
SELECT COUNT(*) AS Nb_Rejets FROM dbo.Rejet_ETL;                         -- 0
SELECT SUM(Reserve_Mm3) AS Somme_DW FROM dbo.Fact_Situation_Barrage WHERE Temps_Key = 20240901;
SELECT Reserve AS Total_Fichier FROM SA_SONEDE.dbo.SA_Barrage
WHERE Source_Fichier = 'BARRAGES-1-9-2024.pdf' AND Barrage = 'TOTAL';

SELECT COUNT(*) AS Nb_Lignes FROM dbo.Fact_Production_Source;                                -- 486
SELECT COUNT(*) AS Volumes_Vides FROM dbo.Fact_Production_Source WHERE Volume_Produit_Mm3 IS NULL;  -- 7 (Zarzis 2018-2024)
SELECT SUM(Volume_Produit_Mm3) AS Total_2017 FROM dbo.Fact_Production_Source WHERE Temps_Key = 20170101;  -- environ 680,5

--verifie E6

SELECT COUNT(*) AS Nb_Lignes FROM dbo.Fact_Production_Pole;                                 -- 56
SELECT SUM(Production_Mm3) AS Total_2017 FROM dbo.Fact_Production_Pole WHERE Temps_Key = 20170101;  -- environ 680,5
  
  
  --Contrôle global (SSMS, base SONEDE_DW)
USE SONEDE_DW;
SELECT 'Dim_Barrage' AS T, COUNT(*) AS N FROM dbo.Dim_Barrage
UNION ALL SELECT 'Dim_Source', COUNT(*) FROM dbo.Dim_Source
UNION ALL SELECT 'Dim_Pole', COUNT(*) FROM dbo.Dim_Pole
UNION ALL SELECT 'Fact_Situation_Barrage', COUNT(*) FROM dbo.Fact_Situation_Barrage
UNION ALL SELECT 'Fact_Production_Source', COUNT(*) FROM dbo.Fact_Production_Source
UNION ALL SELECT 'Fact_Production_Pole', COUNT(*) FROM dbo.Fact_Production_Pole
UNION ALL SELECT 'Rejet_ETL', COUNT(*) FROM dbo.Rejet_ETL;
-- attendu : 36 | 27 | 7 | 864 | 486 | 56 | 0
  --journal ETL, package maître et test final

SELECT TOP 3 * FROM dbo.Log_ETL_Execution ORDER BY Id_Log DESC;
-- 'Succes', 1406 lignes chargées, à chaque exécution du package

