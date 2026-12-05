-- requete 7 (mardi): comparison nombre total de Prelevements entre Stg_Analyses_Bacteriologiques et DW.Fact_Analyses_Bacteriologiques
SELECT
    (SELECT SUM(Nombre_Prelevements)
     FROM SA_SONEDE.Stg_Analyses_Bacteriologiques) AS Total_Staging,

    (SELECT SUM(Nombre_Prelevements)
     FROM DW.Fact_Analyses_Bacteriologiques) AS Total_DW;