SELECT
    COUNT(*) AS Nb_Fact,
    COUNT(Temps_Key) AS Nb_Avec_Temps_Key
FROM DW.Fact_Analyses_Bacteriologiques;