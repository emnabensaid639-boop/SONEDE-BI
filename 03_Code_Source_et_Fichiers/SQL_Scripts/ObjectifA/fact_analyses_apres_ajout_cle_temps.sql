-- Table de faits DW.Fact_Analyses_Bacteriologiques apres ajouter la cle de substitution Temps_Key

SELECT
    Annee,
    Temps_Key,
    Nombre_Prelevements,
    Nombre_Cas_Impropres,
    Taux_Cas_Impropres
FROM DW.Fact_Analyses_Bacteriologiques
ORDER BY Annee;