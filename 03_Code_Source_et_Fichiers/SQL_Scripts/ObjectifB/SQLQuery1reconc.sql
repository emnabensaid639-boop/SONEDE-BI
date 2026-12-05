-- comparison table staging et table de faits objectif B
USE SONEDE_DW;
GO

SELECT
    'Staging' AS Source,
    COUNT(*) AS Nombre_Lignes,
    SUM(Communal) AS Total_Communal,
    SUM(Non_Communal) AS Total_Non_Communal,
    SUM(Ensemble) AS Total_Ensemble
FROM SA_SONEDE.Stg_Taux_Branchement_Menages

UNION ALL

SELECT
    'DW Fact' AS Source,
    COUNT(*) AS Nombre_Lignes,
    SUM(Communal) AS Total_Communal,
    SUM(Non_Communal) AS Total_Non_Communal,
    SUM(Ensemble) AS Total_Ensemble
FROM DW.Fact_Taux_Branchement_Menages;