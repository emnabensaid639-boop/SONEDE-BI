USE SA_SONEDE;

SELECT 'SA_Barrage' AS Table_Staging, COUNT(*) AS Nb_Lignes FROM dbo.SA_Barrage
UNION ALL SELECT 'SA_Production_Source', COUNT(*) FROM dbo.SA_Production_Source
UNION ALL SELECT 'SA_Production_Pole', COUNT(*) FROM dbo.SA_Production_Pole;
-- attendu : 960 | 486 | 64

SELECT TOP 10 Annee, Pole_Production, Production_Mm3
FROM dbo.SA_Production_Pole;