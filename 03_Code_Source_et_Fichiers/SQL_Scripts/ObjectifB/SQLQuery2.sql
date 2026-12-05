-- creation table SA_SONEDE.Stg_Consommation_Domestique

USE SONEDE_DW;
GO

CREATE TABLE SA_SONEDE.Stg_Consommation_Domestique
(
    Annee INT NOT NULL,
    Zone NVARCHAR(50) NOT NULL,
    Consommation_m3_par_abonne DECIMAL(10,2) NOT NULL
);
GO