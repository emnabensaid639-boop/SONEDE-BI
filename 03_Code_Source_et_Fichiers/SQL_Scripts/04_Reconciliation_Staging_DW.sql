-- 1) Comparaison du nombre de lignes
SELECT 'Staging' AS Source, COUNT(*) AS Nb_Lignes
FROM SA_SONEDE.dbo.SA_Analyses_Bacterio
UNION ALL
SELECT 'DW (Fact_Qualite_Eau)', COUNT(*)
FROM SONEDE_DW.dbo.Fact_Qualite_Eau;

-- 2) Comparaison des totaux
SELECT 'Staging' AS Source,
       SUM(Nb_Prelevements) AS Total_Prelevements,
       SUM(Nb_Impropres) AS Total_Impropres,
       SUM(Nb_Prelevements - Nb_Impropres) AS Total_Conformes
FROM SA_SONEDE.dbo.SA_Analyses_Bacterio
UNION ALL
SELECT 'DW (Fact_Qualite_Eau)',
       SUM(Nb_Prelevements),
       SUM(Nb_Impropres),
       SUM(Nb_Conformes)
FROM SONEDE_DW.dbo.Fact_Qualite_Eau;

-- 3) Lignes rejetées (table d'erreurs)
SELECT COUNT(*) AS Nb_Lignes_Rejetees
FROM SONEDE_DW.dbo.Err_Fact_Qualite;

-- 4) Faits sans dimension correspondante (doit être 0)
SELECT COUNT(*) AS Faits_Orphelins
FROM SONEDE_DW.dbo.Fact_Qualite_Eau f
LEFT JOIN SONEDE_DW.dbo.Dim_Temps t ON f.ID_Temps = t.ID_Temps
WHERE t.ID_Temps IS NULL;