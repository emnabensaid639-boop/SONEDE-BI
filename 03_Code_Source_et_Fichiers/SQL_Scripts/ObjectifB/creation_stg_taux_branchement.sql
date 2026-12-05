-- creation table staging Stg_Taux_Branchement_Menages


USE SONEDE_DW;
GO

CREATE TABLE SA_SONEDE.Stg_Taux_Branchement_Menages
(
    Annee INT NOT NULL,
    Gouvernorat NVARCHAR(100) NOT NULL,
    Communal DECIMAL(10,6) NULL,
    Non_Communal DECIMAL(10,6) NULL,
    Ensemble DECIMAL(10,6) NULL
);
GO