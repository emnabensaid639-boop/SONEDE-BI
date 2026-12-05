USE SA_SONEDE;
GO

IF OBJECT_ID('dbo.Log_ETL_Execution', 'U') IS NULL
CREATE TABLE dbo.Log_ETL_Execution (
    ID_Log INT IDENTITY(1,1) PRIMARY KEY,
    Nom_Package VARCHAR(100) NOT NULL,
    Date_Debut DATETIME NOT NULL,
    Date_Fin DATETIME NULL,
    Statut VARCHAR(20) NOT NULL
);
GO

IF OBJECT_ID('dbo.SA_Analyses_Bacterio', 'U') IS NULL
CREATE TABLE dbo.SA_Analyses_Bacterio (
    Annee INT NOT NULL,
    Nb_Prelevements INT NOT NULL,
    Nb_Impropres INT NOT NULL,
    Date_Chargement DATETIME NULL,
    Source_Fichier NVARCHAR(200) NULL
);
GO