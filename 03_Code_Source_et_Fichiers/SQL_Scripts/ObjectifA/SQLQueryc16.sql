USE SONEDE_DW;
GO

SELECT
    Annee,
    Temps_Key,
    Nombre_Prelevements,
    Nombre_Cas_Impropres,
    Taux_Cas_Impropres
FROM DW.Fact_Analyses_Bacteriologiques
ORDER BY Annee;