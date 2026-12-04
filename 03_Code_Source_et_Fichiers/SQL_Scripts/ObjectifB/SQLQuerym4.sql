USE SONEDE_DW;
GO

SELECT
    Temps_Key,
    Annee
FROM DW.Dim_Temps
ORDER BY Annee;