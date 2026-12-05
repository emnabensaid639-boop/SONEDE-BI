/* ============================================================
   Projet SONEDE BI - Entrepot de donnees SONEDE_DW - Sarra
   Objectifs 3 (distribution) et 9 (couverture territoriale)
   Schema en constellation : 4 tables de faits qui partagent
   Dim_Temps, Dim_Territoire (partagees avec l'equipe) et
   Dim_Milieu, Dim_District (propres a ces objectifs).
   Cles substituees IDENTITY(1,1), cles etrangeres, index,
   types DECIMAL(18,3). Les taux ne sont PAS stockes : ils sont
   calcules en DAX (SSAS).
   Le script peut etre relance sans erreur.
   ============================================================ */
USE SONEDE_DW;
GO

/* ---------- 0. Nettoyage de MES objets uniquement ---------- */
IF OBJECT_ID('dbo.Fact_Distribution_Nat','U')  IS NOT NULL DROP TABLE dbo.Fact_Distribution_Nat;
IF OBJECT_ID('dbo.Fact_Distribution_Terr','U') IS NOT NULL DROP TABLE dbo.Fact_Distribution_Terr;
IF OBJECT_ID('dbo.Fact_Desserte_Nat','U')      IS NOT NULL DROP TABLE dbo.Fact_Desserte_Nat;
IF OBJECT_ID('dbo.Fact_Desserte_Terr','U')     IS NOT NULL DROP TABLE dbo.Fact_Desserte_Terr;
IF OBJECT_ID('dbo.Dim_District','U')           IS NOT NULL DROP TABLE dbo.Dim_District;
IF OBJECT_ID('dbo.Dim_Milieu','U')             IS NOT NULL DROP TABLE dbo.Dim_Milieu;
GO

/* ---------- A. Dimensions PARTAGEES (version provisoire) ----------
   Creees seulement si elles n'existent pas encore. A remplacer par
   la version validee par l'equipe (memes noms de cles : Temps_Key,
   Territoire_Key). */

-- Grain : un mois. Les donnees annuelles (desserte) sont rattachees
-- au mois 12 de l'annee (photo de fin d'annee, car la population est un stock).
IF OBJECT_ID('dbo.Dim_Temps','U') IS NULL
CREATE TABLE dbo.Dim_Temps (
    Temps_Key        INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Date_Debut_Mois  DATE        NOT NULL,
    Annee            INT         NOT NULL,
    Trimestre        INT         NOT NULL,
    Mois_Num         INT         NOT NULL,
    Mois_Nom         VARCHAR(20) NOT NULL,
    CONSTRAINT UQ_Dim_Temps_AnneeMois UNIQUE (Annee, Mois_Num)
);

-- Grain : un gouvernorat (24 lignes). Zone = region de developpement.
IF OBJECT_ID('dbo.Dim_Territoire','U') IS NULL
CREATE TABLE dbo.Dim_Territoire (
    Territoire_Key   INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Code_Gouvernorat VARCHAR(10) NULL,
    Nom_Gouvernorat  VARCHAR(50) NOT NULL,
    Zone             VARCHAR(30) NULL,
    CONSTRAINT UQ_Dim_Territoire_Nom UNIQUE (Nom_Gouvernorat)
);
GO

/* ---------- B. Dimensions propres a mes objectifs ---------- */

-- 2 lignes : Communal / Non communal
CREATE TABLE dbo.Dim_Milieu (
    Milieu_Key  INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Nom_Milieu  VARCHAR(20) NOT NULL,
    CONSTRAINT UQ_Dim_Milieu_Nom UNIQUE (Nom_Milieu)
);

-- Districts SONEDE du fichier "distribue par gouvernorat" (Grand Sfax, Jerba...),
-- chacun rattache a un gouvernorat (hierarchie Zone > Gouvernorat > District).
CREATE TABLE dbo.Dim_District (
    District_Key    INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Nom_District    VARCHAR(50) NOT NULL,
    Territoire_Key  INT NOT NULL,
    CONSTRAINT UQ_Dim_District_Nom UNIQUE (Nom_District),
    CONSTRAINT FK_Dim_District_Territoire FOREIGN KEY (Territoire_Key)
        REFERENCES dbo.Dim_Territoire(Territoire_Key)
);
CREATE INDEX IX_Dim_District_Territoire ON dbo.Dim_District(Territoire_Key);
GO

/* ---------- C. Tables de faits ---------- */

-- Grain : 1 ligne par mois (national). Source : volume distribue national.
CREATE TABLE dbo.Fact_Distribution_Nat (
    Distribution_Nat_Key   BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Temps_Key              INT NOT NULL,
    Volume_Distribue_1000m3 DECIMAL(18,3) NOT NULL,
    CONSTRAINT UQ_FDN_Grain UNIQUE (Temps_Key),
    CONSTRAINT FK_FDN_Temps FOREIGN KEY (Temps_Key) REFERENCES dbo.Dim_Temps(Temps_Key)
);

-- Grain : 1 ligne par mois et par district. Source : volume distribue par territoire.
CREATE TABLE dbo.Fact_Distribution_Terr (
    Distribution_Terr_Key  BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Temps_Key              INT NOT NULL,
    District_Key           INT NOT NULL,
    Volume_Distribue_1000m3 DECIMAL(18,3) NOT NULL,
    CONSTRAINT UQ_FDT_Grain UNIQUE (Temps_Key, District_Key),
    CONSTRAINT FK_FDT_Temps    FOREIGN KEY (Temps_Key)    REFERENCES dbo.Dim_Temps(Temps_Key),
    CONSTRAINT FK_FDT_District FOREIGN KEY (District_Key) REFERENCES dbo.Dim_District(District_Key)
);
CREATE INDEX IX_FDT_District ON dbo.Fact_Distribution_Terr(District_Key);

-- Grain : 1 ligne par annee (mois 12), par gouvernorat et par milieu.
-- Les populations sont des STOCKS (ne jamais additionner sur plusieurs annees).
-- Pop_Desservie_GR : Genie rural, nul pour le milieu communal.
CREATE TABLE dbo.Fact_Desserte_Terr (
    Desserte_Terr_Key      BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Temps_Key              INT NOT NULL,
    Territoire_Key         INT NOT NULL,
    Milieu_Key             INT NOT NULL,
    Pop_Effectif_Milliers          DECIMAL(18,3) NULL,
    Pop_Desservie_SONEDE_Milliers  DECIMAL(18,3) NULL,
    Pop_Desservie_GR_Milliers      DECIMAL(18,3) NULL,
    CONSTRAINT UQ_FDsT_Grain UNIQUE (Temps_Key, Territoire_Key, Milieu_Key),
    CONSTRAINT FK_FDsT_Temps      FOREIGN KEY (Temps_Key)      REFERENCES dbo.Dim_Temps(Temps_Key),
    CONSTRAINT FK_FDsT_Territoire FOREIGN KEY (Territoire_Key) REFERENCES dbo.Dim_Territoire(Territoire_Key),
    CONSTRAINT FK_FDsT_Milieu     FOREIGN KEY (Milieu_Key)     REFERENCES dbo.Dim_Milieu(Milieu_Key)
);
CREATE INDEX IX_FDsT_Territoire ON dbo.Fact_Desserte_Terr(Territoire_Key);
CREATE INDEX IX_FDsT_Milieu     ON dbo.Fact_Desserte_Terr(Milieu_Key);

-- Grain : 1 ligne par annee (mois 12) et par milieu (national, 2000-2023).
CREATE TABLE dbo.Fact_Desserte_Nat (
    Desserte_Nat_Key       BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Temps_Key              INT NOT NULL,
    Milieu_Key             INT NOT NULL,
    Pop_Effectif_Milliers          DECIMAL(18,3) NULL,
    Pop_Desservie_SONEDE_Milliers  DECIMAL(18,3) NULL,
    Pop_Desservie_GR_Milliers      DECIMAL(18,3) NULL,
    CONSTRAINT UQ_FDsN_Grain UNIQUE (Temps_Key, Milieu_Key),
    CONSTRAINT FK_FDsN_Temps  FOREIGN KEY (Temps_Key)  REFERENCES dbo.Dim_Temps(Temps_Key),
    CONSTRAINT FK_FDsN_Milieu FOREIGN KEY (Milieu_Key) REFERENCES dbo.Dim_Milieu(Milieu_Key)
);
CREATE INDEX IX_FDsN_Milieu ON dbo.Fact_Desserte_Nat(Milieu_Key);
GO

/* ---------- D. Donnees de reference minimales ---------- */
INSERT INTO dbo.Dim_Milieu (Nom_Milieu) VALUES ('Communal'), ('Non communal');
GO

/* ---------- E. Verification ---------- */
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME LIKE 'Dim[_]%' OR TABLE_NAME LIKE 'Fact[_]%'
ORDER BY TABLE_NAME;

SELECT name AS Cle_Etrangere, OBJECT_NAME(parent_object_id) AS Table_Fille,
       OBJECT_NAME(referenced_object_id) AS Table_Parente
FROM sys.foreign_keys ORDER BY Table_Fille;
GO
