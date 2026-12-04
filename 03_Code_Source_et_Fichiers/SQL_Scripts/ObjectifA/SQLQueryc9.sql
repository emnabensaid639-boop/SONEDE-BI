USE SONEDE_DW;
GO

SELECT
    COUNT(*) AS Nb_Fact,
    COUNT(Temps_Key) AS Nb_Fact_Avec_Temps_Key,
    COUNT(DISTINCT Temps_Key) AS Nb_Temps_Distincts
FROM DW.Fact_Analyses_Bacteriologiques;