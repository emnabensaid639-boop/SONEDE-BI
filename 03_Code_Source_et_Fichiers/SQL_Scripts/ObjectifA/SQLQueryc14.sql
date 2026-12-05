USE SONEDE_DW;
GO

SELECT
    COUNT(*) AS Nb_Lignes,
    COUNT(DISTINCT Annee) AS Nb_Annees,
    MIN(Annee) AS Annee_Min,
    MAX(Annee) AS Annee_Max
FROM DW.Dim_Temps;