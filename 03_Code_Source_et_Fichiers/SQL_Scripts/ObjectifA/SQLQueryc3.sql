USE SONEDE_DW;
GO

INSERT INTO DW.Dim_Temps (Annee)
SELECT DISTINCT Annee
FROM SA_SONEDE.Stg_Analyses_Bacteriologiques;
GO