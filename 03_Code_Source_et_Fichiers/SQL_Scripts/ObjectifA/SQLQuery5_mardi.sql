-- requete 5 (mardi) : comparison nombre de lignes entre Stg_Analyses_Bacteriologiques et Fact_Analyses_Bacteriologiques
SELECT COUNT(*) AS Nombre_Staging
FROM SA_SONEDE.Stg_Analyses_Bacteriologiques;

SELECT COUNT(*) AS Nombre_DW
FROM DW.Fact_Analyses_Bacteriologiques;