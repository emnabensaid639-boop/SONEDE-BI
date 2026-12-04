USE SONEDE_DW;
GO
IF OBJECT_ID('dbo.Erreur_ETL','U') IS NULL
CREATE TABLE dbo.Erreur_ETL (
    Id_Erreur   INT IDENTITY(1,1) PRIMARY KEY,
    Package_Nom VARCHAR(100),
    Table_Cible VARCHAR(100),
    Cle_Source  VARCHAR(200),
    Message     VARCHAR(500),
    Date_Erreur DATETIME DEFAULT GETDATE()
);
GO
SELECT * FROM dbo.Erreur_ETL;