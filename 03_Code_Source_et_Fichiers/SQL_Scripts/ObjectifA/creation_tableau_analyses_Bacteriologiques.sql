-- tableau analyses Bacteriologiques

USE SONEDE_DW;
GO

CREATE TABLE SA_SONEDE.Stg_Analyses_Bacteriologiques
(
    Annee INT NOT NULL,
    Nombre_Prelevements INT NOT NULL,
    Nombre_Cas_Impropres INT NOT NULL,
    Taux_Cas_Impropres DECIMAL(5,2) NULL
);
GO