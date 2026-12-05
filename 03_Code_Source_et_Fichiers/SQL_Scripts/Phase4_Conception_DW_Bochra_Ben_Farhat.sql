CREATE DATABASE SONEDE_DW;
GO

USE SONEDE_DW;
GO

-- Dimensions
CREATE TABLE Dim_Temps
(
    Temps_Key INT PRIMARY KEY,
    Annee INT,
    Trimestre INT NULL,
    Mois INT NULL
);
GO
CREATE TABLE Dim_Region
(
    Region_Key INT IDENTITY(1,1) PRIMARY KEY,
    Nom_Region NVARCHAR(100)
);
GO
CREATE TABLE Dim_Usage
(
    Usage_Key INT IDENTITY(1,1) PRIMARY KEY,
    Type_Usage NVARCHAR(50)
);
GO
-- Facts
CREATE TABLE Fact_Distribution
(
    Distribution_Key INT IDENTITY(1,1) PRIMARY KEY,
    Temps_Key INT,
    Volume_Distribue_1000m3 DECIMAL(18,3),

    FOREIGN KEY (Temps_Key)
    REFERENCES Dim_Temps(Temps_Key)
);
GO
CREATE TABLE Fact_Fuites
(
    Fuite_Key INT IDENTITY(1,1) PRIMARY KEY,
    Temps_Key INT,

    Adduction INT,
    Distribution INT,
    Branchement INT,

    FOREIGN KEY (Temps_Key)
    REFERENCES Dim_Temps(Temps_Key)
);
GO
CREATE TABLE Fact_Casses
(
    Casse_Key INT IDENTITY(1,1) PRIMARY KEY,
    Temps_Key INT,

    Adduction_Casses_Spontanees INT,
    Adduction_Casses_Provoquees INT,
    Distribution_Casses_Spontanees INT,
    Distribution_Casses_Provoquees INT,

    FOREIGN KEY (Temps_Key)
    REFERENCES Dim_Temps(Temps_Key)
);
GO
CREATE TABLE Fact_Abonnes
(
    Abonne_Key INT IDENTITY(1,1) PRIMARY KEY,
    Temps_Key INT,

    Domestique_Branche INT,
    Domestique_Non_Branche INT,
    Commerce INT,
    Administration INT,
    Municipal INT,
    Industrie INT,
    Tourisme INT,
    Divers INT,

    FOREIGN KEY (Temps_Key)
    REFERENCES Dim_Temps(Temps_Key)
);
GO
CREATE TABLE Fact_Branchements
(
    Branchements_Key INT IDENTITY(1,1) PRIMARY KEY,

    Region_Key INT,

    Entreprise INT,
    SONEDE INT,
    Total_Branchements INT,

    FOREIGN KEY (Region_Key)
    REFERENCES Dim_Region(Region_Key)
);
GO
CREATE TABLE Fact_Qualite
(
    Qualite_Key INT IDENTITY(1,1) PRIMARY KEY,

    Temps_Key INT,

    Nombre_Prelevements INT,
    Nombre_Cas_Impropres INT,
    Pourcentage_Cas_Impropres FLOAT,

    FOREIGN KEY (Temps_Key)
    REFERENCES Dim_Temps(Temps_Key)
);
GO