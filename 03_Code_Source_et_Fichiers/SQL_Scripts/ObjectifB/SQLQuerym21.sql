USE SONEDE_DW;
GO

SELECT
    (SELECT COUNT(*)
     FROM SA_SONEDE.Stg_Taux_Branchement_Menages) AS Nb_Staging,

    (SELECT COUNT(*)
     FROM DW.Fact_Taux_Branchement_Menages) AS Nb_DW;