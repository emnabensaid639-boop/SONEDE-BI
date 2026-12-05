USE SONEDE_DW;
GO

SELECT
    'Staging' AS Source,
    COUNT(*) AS Nombre_Lignes,
    SUM(Nombre_Prelevements) AS Total_Prelevements,
    SUM(Nombre_Cas_Impropres) AS Total_Cas_Impropres
FROM SA_SONEDE.Stg_Analyses_Bacteriologiques

UNION ALL

SELECT
    'DW Fact' AS Source,
    COUNT(*) AS Nombre_Lignes,
    SUM(Nombre_Prelevements) AS Total_Prelevements,
    SUM(Nombre_Cas_Impropres) AS Total_Cas_Impropres
FROM DW.Fact_Analyses_Bacteriologiques;