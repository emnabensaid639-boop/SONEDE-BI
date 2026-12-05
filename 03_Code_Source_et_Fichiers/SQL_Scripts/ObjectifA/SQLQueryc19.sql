USE SONEDE_DW;
GO

SELECT
    (SELECT COUNT(*)
     FROM SA_SONEDE.Stg_Analyses_Bacteriologiques) AS Nb_Staging,

    (SELECT COUNT(*)
     FROM DW.Fact_Analyses_Bacteriologiques) AS Nb_DW,

    (SELECT SUM(Nombre_Prelevements)
     FROM SA_SONEDE.Stg_Analyses_Bacteriologiques) AS Prelevements_Staging,

    (SELECT SUM(Nombre_Prelevements)
     FROM DW.Fact_Analyses_Bacteriologiques) AS Prelevements_DW,

    (SELECT SUM(Nombre_Cas_Impropres)
     FROM SA_SONEDE.Stg_Analyses_Bacteriologiques) AS Cas_Impropres_Staging,

    (SELECT SUM(Nombre_Cas_Impropres)
     FROM DW.Fact_Analyses_Bacteriologiques) AS Cas_Impropres_DW;