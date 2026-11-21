/* =====================================================================
   03_Create_DW_Etudiant1.sql  -  Tables de l'etudiant 1 dans SONEDE_DW
   Objectifs 1 (ressources hydriques) et 2 (production d'eau potable)
   Pre-requis : Dim_Temps existe deja (02_Dim_Temps_partagee.sql).
   ===================================================================== */
USE SONEDE_DW;
GO

/* ---------- Nettoyage (faits d'abord, puis dimensions) ---------- */
IF OBJECT_ID('dbo.Fact_Situation_Barrage')  IS NOT NULL DROP TABLE dbo.Fact_Situation_Barrage;
IF OBJECT_ID('dbo.Fact_Production_Source')  IS NOT NULL DROP TABLE dbo.Fact_Production_Source;
IF OBJECT_ID('dbo.Fact_Production_Pole')    IS NOT NULL DROP TABLE dbo.Fact_Production_Pole;
IF OBJECT_ID('dbo.Dim_Barrage') IS NOT NULL DROP TABLE dbo.Dim_Barrage;
IF OBJECT_ID('dbo.Dim_Source')  IS NOT NULL DROP TABLE dbo.Dim_Source;
IF OBJECT_ID('dbo.Dim_Pole')    IS NOT NULL DROP TABLE dbo.Dim_Pole;
GO

/* ---------- Dimensions ---------- */
CREATE TABLE dbo.Dim_Barrage (
    Barrage_Key            INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Nom_Barrage            NVARCHAR(100) NOT NULL UNIQUE,   -- cle naturelle (TRIM + UPPER)
    Nom_Arabe              NVARCHAR(100) NULL,
    Region                 NVARCHAR(20)  NULL,              -- Nord / Centre / Cap-Bon (deduite des sous-totaux)
    Gouvernorat            NVARCHAR(50)  NULL,              -- enrichissement ONAGRI
    Latitude               DECIMAL(9,6)  NULL,              -- enrichissement
    Longitude              DECIMAL(9,6)  NULL,
    Annee_Mise_Service     SMALLINT      NULL,
    Capacite_Nominale_Mm3  DECIMAL(18,3) NULL,
    Source_Capacite        NVARCHAR(30)  NULL               -- 'ONAGRI' ou 'Derivee (stock/taux)'
);

CREATE TABLE dbo.Dim_Source (
    Source_Key           INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Nom_Source           NVARCHAR(100) NOT NULL,            -- ex. Belli
    Type_Source          NVARCHAR(50)  NOT NULL,            -- ex. Eaux Traitees (tel que dans le fichier)
    Categorie_Ressource  NVARCHAR(30)  NULL,                -- Surface / Souterraine / Dessalement ...
    CONSTRAINT UQ_Dim_Source UNIQUE (Type_Source, Nom_Source)
);

CREATE TABLE dbo.Dim_Pole (
    Pole_Key   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Nom_Pole   NVARCHAR(100) NOT NULL UNIQUE
);
GO

/* ---------- Faits ---------- */
/* Grain : 1 ligne = 1 barrage x 1 date de situation (1er du mois) -> 36 x 24 = 864 lignes attendues */
CREATE TABLE dbo.Fact_Situation_Barrage (
    Temps_Key             INT NOT NULL REFERENCES dbo.Dim_Temps(Temps_Key),
    Barrage_Key           INT NOT NULL REFERENCES dbo.Dim_Barrage(Barrage_Key),
    Reserve_Mm3           DECIMAL(18,3) NULL,   -- STOCK : additif entre barrages, PAS dans le temps
    Reserve_N1_Mm3        DECIMAL(18,3) NULL,   -- stock a la meme date, annee precedente
    Capacite_Mm3          DECIMAL(18,3) NULL,   -- capacite du barrage (additif entre barrages)
    Taux_Source_Pct       DECIMAL(6,2)  NULL,   -- taux du fichier : NON ADDITIF, controle uniquement
    Apports_Mois_Mm3      DECIMAL(18,3) NULL,   -- additif
    Apports_Cumules_Mm3   DECIMAL(18,3) NULL,   -- cumul de l'annee hydrologique : NON additif dans le temps
    CONSTRAINT PK_Fact_Situation_Barrage PRIMARY KEY (Temps_Key, Barrage_Key)
);
CREATE INDEX IX_FSB_Barrage ON dbo.Fact_Situation_Barrage(Barrage_Key);

/* Grain : 1 ligne = 1 source x 1 annee (Temps_Key = 1er janvier) -> 27 x 18 = 486 lignes attendues */
CREATE TABLE dbo.Fact_Production_Source (
    Temps_Key           INT NOT NULL REFERENCES dbo.Dim_Temps(Temps_Key),
    Source_Key          INT NOT NULL REFERENCES dbo.Dim_Source(Source_Key),
    Volume_Produit_Mm3  DECIMAL(18,5) NULL,     -- NULL = non renseigne (ex. Zarzis 2018-2024) ; 0 = non en service
    CONSTRAINT PK_Fact_Production_Source PRIMARY KEY (Temps_Key, Source_Key)
);
CREATE INDEX IX_FPS_Source ON dbo.Fact_Production_Source(Source_Key);

/* Grain : 1 ligne = 1 pole x 1 annee (Temps_Key = 1er janvier) -> 7 x 8 = 56 lignes (TOTAL exclu) */
CREATE TABLE dbo.Fact_Production_Pole (
    Temps_Key       INT NOT NULL REFERENCES dbo.Dim_Temps(Temps_Key),
    Pole_Key        INT NOT NULL REFERENCES dbo.Dim_Pole(Pole_Key),
    Production_Mm3  DECIMAL(18,6) NULL,
    CONSTRAINT PK_Fact_Production_Pole PRIMARY KEY (Temps_Key, Pole_Key)
);
CREATE INDEX IX_FPP_Pole ON dbo.Fact_Production_Pole(Pole_Key);
GO

/* ---------- Journal ETL et lignes rejetees (communs, crees si absents) ---------- */
IF OBJECT_ID('dbo.Log_ETL_Execution') IS NULL
CREATE TABLE dbo.Log_ETL_Execution (
    Id_Log          INT IDENTITY(1,1) PRIMARY KEY,
    Package_Nom     VARCHAR(100),
    Debut           DATETIME,
    Fin             DATETIME,
    Statut          VARCHAR(20),
    Lignes_Chargees INT,
    Message         VARCHAR(500)
);

IF OBJECT_ID('dbo.Rejet_ETL') IS NULL
CREATE TABLE dbo.Rejet_ETL (
    Id_Rejet        INT IDENTITY(1,1) PRIMARY KEY,
    Table_Cible     VARCHAR(100),
    Fichier_Source  NVARCHAR(150),
    Ligne_Source    NVARCHAR(20),
    Motif           NVARCHAR(300),
    Date_Rejet      DATETIME NOT NULL DEFAULT GETDATE()
);
GO

/* ---------- Verification ---------- */
SELECT t.name AS Table_DW, SUM(CASE WHEN c.column_id IS NOT NULL THEN 1 ELSE 0 END) AS Nb_Colonnes
FROM sys.tables t JOIN sys.columns c ON c.object_id = t.object_id
GROUP BY t.name ORDER BY t.name;
-- attendu : Dim_Barrage 10, Dim_Pole 2, Dim_Source 4, Dim_Temps 8,
--           Fact_Production_Pole 3, Fact_Production_Source 3, Fact_Situation_Barrage 8,
--           Log_ETL_Execution 7, Rejet_ETL 6
