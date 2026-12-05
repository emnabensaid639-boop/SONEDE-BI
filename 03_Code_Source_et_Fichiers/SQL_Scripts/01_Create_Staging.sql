/* =====================================================================
   01_Create_Staging.sql  -  Zone de staging SA_SONEDE  (Etudiant 1)
   Regle du staging : tout en NVARCHAR, aucune transformation, on garde
   les lignes telles que dans la source (y compris sous-totaux et TOTAL).
   ===================================================================== */
USE SA_SONEDE;
GO

/* ---- 1. Barrages (24 mois x 40 lignes = 960 lignes attendues) ---- */
IF OBJECT_ID('dbo.SA_Barrage') IS NOT NULL DROP TABLE dbo.SA_Barrage;
CREATE TABLE dbo.SA_Barrage (
    Source_Fichier    NVARCHAR(100),   -- ex. BARRAGES-1-9-2024.pdf  (contient la date)
    Feuille           NVARCHAR(20),    -- Feuil1 ... Feuil24
    Disposition       NVARCHAR(5),     -- A ou B (decalage de colonnes dans la source)
    Ligne_Source      NVARCHAR(10),    -- numero de ligne dans la feuille d'origine
    Barrage           NVARCHAR(100),   -- brut : inclut S /T Nord, S /T CENTRE, S/T CAP-BON, TOTAL
    Apports_Mois      NVARCHAR(50),    -- texte, virgule decimale
    Apports_Cumules   NVARCHAR(50),
    Taux_Remplissage  NVARCHAR(50),
    Reserve           NVARCHAR(50),
    Reserve_N1        NVARCHAR(50),
    Barrage_Arabe     NVARCHAR(200),   -- contient des caracteres invisibles
    Date_Chargement   DATETIME NOT NULL DEFAULT GETDATE()
);
GO

/* ---- 2. Production par source (486 lignes attendues) ---- */
IF OBJECT_ID('dbo.SA_Production_Source') IS NOT NULL DROP TABLE dbo.SA_Production_Source;
CREATE TABLE dbo.SA_Production_Source (
    Annee                      NVARCHAR(10),
    Source                     NVARCHAR(150),   -- brut : 'Eaux Traitées-Belli' (type + nom)
    Volume_produit_million_m3  NVARCHAR(50),
    Date_Chargement            DATETIME NOT NULL DEFAULT GETDATE()
);
GO

/* ---- 3. Production par pole (64 lignes attendues, TOTAL inclus) ---- */
IF OBJECT_ID('dbo.SA_Production_Pole') IS NOT NULL DROP TABLE dbo.SA_Production_Pole;
CREATE TABLE dbo.SA_Production_Pole (
    Annee                  NVARCHAR(10),
    Pole_Production        NVARCHAR(150),
    Production_Mm3         NVARCHAR(50),
    Date_Chargement        DATETIME NOT NULL DEFAULT GETDATE()
);
GO

/* ---- Verification de la structure ---- */
SELECT TABLE_NAME, COUNT(*) AS Nb_Colonnes
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN ('SA_Barrage','SA_Production_Source','SA_Production_Pole')
GROUP BY TABLE_NAME;   -- attendu : 12, 4, 4
