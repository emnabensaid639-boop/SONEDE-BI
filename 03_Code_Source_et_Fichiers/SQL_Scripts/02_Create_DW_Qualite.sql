IF DB_ID('SONEDE_DW') IS NULL
    CREATE DATABASE SONEDE_DW;
GO

USE SONEDE_DW;
GO

IF OBJECT_ID('dbo.Dim_Temps', 'U') IS NULL
CREATE TABLE dbo.Dim_Temps (
    ID_Temps INT IDENTITY(1,1) PRIMARY KEY,
    Annee INT NOT NULL UNIQUE
);
GO

IF OBJECT_ID('dbo.Fact_Qualite_Eau', 'U') IS NULL
CREATE TABLE dbo.Fact_Qualite_Eau (
    ID_Fait BIGINT IDENTITY(1,1) PRIMARY KEY,
    ID_Temps INT NOT NULL,
    Nb_Prelevements INT NOT NULL,
    Nb_Impropres INT NOT NULL,
    Nb_Conformes INT NOT NULL,
    CONSTRAINT FK_FactQualite_Temps
        FOREIGN KEY (ID_Temps) REFERENCES dbo.Dim_Temps(ID_Temps)
);
GO