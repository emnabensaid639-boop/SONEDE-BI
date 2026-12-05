-- requete 8 (mardi) : comparison nombre total cas Impropres entre Stg_Analyses_Bacteriologiques et Fact_Analyses_Bacteriologiques

SELECT
    (SELECT SUM(Nombre_Cas_Impropres)
     FROM SA_SONEDE.Stg_Analyses_Bacteriologiques) AS Total_Staging,

    (SELECT SUM(Nombre_Cas_Impropres)
     FROM DW.Fact_Analyses_Bacteriologiques) AS Total_DW;