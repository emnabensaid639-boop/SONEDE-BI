USE SA_SONEDE;
GO

CREATE TABLE STG_Production
(
    Annee INT,
    Source_Production NVARCHAR(100),
    Volume_Produit DECIMAL(18,3)
);
GO

CREATE TABLE STG_Distribution
(
    Annee INT,
    Mois NVARCHAR(20),
    Volume_Distribue_1000m3 DECIMAL(18,3)
);
GO

CREATE TABLE STG_Fuites
(
    Annee INT,
    Adduction INT,
    Distribution INT,
    Branchement INT
);
GO

CREATE TABLE STG_Casses
(
    Annee INT,
    Adduction_Casses_Spontanees INT,
    Adduction_Casses_Provoquees INT,
    Distribution_Casses_Spontanees INT,
    Distribution_Casses_Provoquees INT
);
GO

CREATE TABLE STG_Abonnes
(
    Annee_Trimestre NVARCHAR(20),
    Domestique_Branche INT,
    Domestique_Non_Branche INT,
    Commerce INT,
    Administration INT,
    Municipal INT,
    Industrie INT,
    Tourisme INT,
    Divers INT
);
GO

CREATE TABLE STG_Branchements
(
    Region NVARCHAR(100),
    Entreprise INT,
    SONEDE INT,
    Total_Branchements INT
);
GO

CREATE TABLE STG_Qualite
(
    Annee INT,
    Nombre_Prelevements INT,
    Nombre_Cas_Impropres INT,
    Pourcentage_Cas_Impropres FLOAT
);
GO