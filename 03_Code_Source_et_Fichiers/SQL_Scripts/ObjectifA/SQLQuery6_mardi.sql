-- requete 6 (Mardi): comparison nombre de lignes entre Stg_Analyses_Bacteriologiques et Fact_Analyses_Bacteriologiques

USE SONEDE_DW;
GO

SELECT
    (SELECT COUNT(*) 
     FROM SA_SONEDE.Stg_Analyses_Bacteriologiques) AS Nb_Staging,
    
    (SELECT COUNT(*) 
     FROM DW.Fact_Analyses_Bacteriologiques) AS Nb_DW;