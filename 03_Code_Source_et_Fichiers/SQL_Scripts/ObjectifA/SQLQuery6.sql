--creation FactAnalyses

USE SONEDE_DW;
GO

CREATE TABLE DW.Fact_Analyses_Bacteriologiques
(
    Annee INT NOT NULL,
    Nombre_Prelevements INT NOT NULL,
    Nombre_Cas_Impropres INT NOT NULL,
    Taux_Cas_Impropres DECIMAL(5,2) NULL
);
GO