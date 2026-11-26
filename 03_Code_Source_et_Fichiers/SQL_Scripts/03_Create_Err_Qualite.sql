USE SONEDE_DW;
GO

IF OBJECT_ID('dbo.Err_Fact_Qualite', 'U') IS NULL
CREATE TABLE dbo.Err_Fact_Qualite (
    ID_Err INT IDENTITY(1,1) PRIMARY KEY,
    Annee INT NULL,
    Nb_Prelevements INT NULL,
    Nb_Impropres INT NULL,
    Motif NVARCHAR(200) NULL,
    Date_Erreur DATETIME NOT NULL DEFAULT GETDATE()
);
GO