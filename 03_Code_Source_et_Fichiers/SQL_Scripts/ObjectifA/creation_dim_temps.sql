USE SONEDE_DW;
GO

CREATE TABLE DW.Dim_Temps
(
    Temps_Key INT IDENTITY(1,1) NOT NULL,
    Annee INT NOT NULL,
    
    CONSTRAINT PK_Dim_Temps
        PRIMARY KEY (Temps_Key),

    CONSTRAINT UQ_Dim_Temps_Annee
        UNIQUE (Annee)
);
GO