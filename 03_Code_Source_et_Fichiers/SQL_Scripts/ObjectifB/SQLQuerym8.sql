USE SONEDE_DW;
GO

UPDATE F
SET F.Temps_Key = D.Temps_Key
FROM DW.Fact_Taux_Branchement_Menages AS F
INNER JOIN DW.Dim_Temps AS D
    ON F.Annee = D.Annee;
GO