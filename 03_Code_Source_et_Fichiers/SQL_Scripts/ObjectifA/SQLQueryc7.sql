SELECT
    F.Annee,
    F.Temps_Key,
    D.Annee AS Dim_Annee
FROM DW.Fact_Analyses_Bacteriologiques AS F
INNER JOIN DW.Dim_Temps AS D
    ON F.Temps_Key = D.Temps_Key
ORDER BY F.Annee;