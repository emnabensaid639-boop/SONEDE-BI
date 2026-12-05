-- creation table de faits Fact_Consommation_Domestique

USE SONEDE_DW;
GO

CREATE TABLE DW.Fact_Consommation_Domestique
(
    Annee INT NOT NULL,
    Zone NVARCHAR(50) NOT NULL,
    Consommation_m3_par_abonne DECIMAL(10,2) NOT NULL
);
GO