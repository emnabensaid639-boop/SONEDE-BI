SELECT
    F.Annee,
    F.Temps_Key,
    D.Annee
FROM DW.Fact_Analyses_Bacteriologiques F
JOIN DW.Dim_Temps D
    ON F.Temps_Key = D.Temps_Key
ORDER BY F.Annee;