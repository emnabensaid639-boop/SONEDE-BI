/* ============================================================
   Projet SONEDE BI - Donnees de reference - Sarra
   1) Dim_Temps (SONEDE_DW) : calendrier mensuel 2000-01 a 2024-12
   2) Tables de correspondance dans SA_SONEDE :
      SA_Ref_Gouvernorat (gouvernorat -> zone)
      SA_Ref_District    (district SONEDE -> gouvernorat)
   Dim_Territoire et Dim_District seront alimentees par SSIS
   a partir de ces deux tables (etape suivante).
   Le script peut etre relance sans erreur.
   ============================================================ */

/* ---------- 1. Calendrier mensuel ---------- */
USE SONEDE_DW;
GO
IF NOT EXISTS (SELECT 1 FROM dbo.Dim_Temps)
BEGIN
    ;WITH M AS (
        SELECT CAST('2000-01-01' AS DATE) AS D
        UNION ALL
        SELECT DATEADD(MONTH, 1, D) FROM M WHERE D < '2024-12-01'
    )
    INSERT INTO dbo.Dim_Temps (Date_Debut_Mois, Annee, Trimestre, Mois_Num, Mois_Nom)
    SELECT D, YEAR(D), DATEPART(QUARTER, D), MONTH(D),
           CHOOSE(MONTH(D), 'Janvier','Fevrier','Mars','Avril','Mai','Juin',
                            'Juillet','Aout','Septembre','Octobre','Novembre','Decembre')
    FROM M
    OPTION (MAXRECURSION 400);
END
GO

/* ---------- 2. Tables de correspondance (staging) ---------- */
USE SA_SONEDE;
GO

-- Gouvernorat -> zone (7 regions de developpement). A valider avec une source officielle.
IF OBJECT_ID('dbo.SA_Ref_Gouvernorat','U') IS NOT NULL DROP TABLE dbo.SA_Ref_Gouvernorat;
CREATE TABLE dbo.SA_Ref_Gouvernorat (
    Gouvernorat NVARCHAR(255),
    Zone        NVARCHAR(255)
);
INSERT INTO dbo.SA_Ref_Gouvernorat (Gouvernorat, Zone) VALUES
 ('Tunis','Grand Tunis'), ('Ariana','Grand Tunis'), ('Ben Arous','Grand Tunis'), ('Manouba','Grand Tunis'),
 ('Nabeul','Nord-Est'), ('Zaghouan','Nord-Est'), ('Bizerte','Nord-Est'),
 ('Beja','Nord-Ouest'), ('Jendouba','Nord-Ouest'), ('Le Kef','Nord-Ouest'), ('Siliana','Nord-Ouest'),
 ('Sousse','Centre-Est'), ('Monastir','Centre-Est'), ('Mahdia','Centre-Est'), ('Sfax','Centre-Est'),
 ('Kairouan','Centre-Ouest'), ('Kasserine','Centre-Ouest'), ('Sidi Bouzid','Centre-Ouest'),
 ('Gabes','Sud-Est'), ('Medenine','Sud-Est'), ('Tataouine','Sud-Est'),
 ('Gafsa','Sud-Ouest'), ('Tozeur','Sud-Ouest'), ('Kebili','Sud-Ouest');

-- District SONEDE (fichier "distribue par gouvernorat") -> gouvernorat
IF OBJECT_ID('dbo.SA_Ref_District','U') IS NOT NULL DROP TABLE dbo.SA_Ref_District;
CREATE TABLE dbo.SA_Ref_District (
    District    NVARCHAR(255),
    Gouvernorat NVARCHAR(255)
);
INSERT INTO dbo.SA_Ref_District (District, Gouvernorat) VALUES
 ('Bizerte','Bizerte'), ('Ml Bourguiba','Bizerte'),
 ('Jendouba','Jendouba'), ('Le Kef','Le Kef'), ('Siliana','Siliana'), ('Beja','Beja'),
 ('Nabeul','Nabeul'), ('Ml Temime','Nabeul'), ('Grombalia','Nabeul'), ('Zaghouan','Zaghouan'),
 ('Grand Sousse','Sousse'), ('Moknine','Monastir'), ('Monastir','Monastir'), ('Mahdia','Mahdia'),
 ('Kairouan','Kairouan'), ('Kasserine','Kasserine'), ('Grand Sfax','Sfax'),
 ('Gafsa','Gafsa'), ('Tozeur','Tozeur'), ('Sidi Bouzid','Sidi Bouzid'),
 ('Gabes','Gabes'), ('Kebili','Kebili'), ('Medenine','Medenine'), ('Jerba','Medenine'), ('Tataouine','Tataouine');
GO

/* ---------- 3. Verification ---------- */
SELECT 'Dim_Temps' AS Table_Nom, COUNT(*) AS Nb_Lignes, MIN(Annee) AS Min_Annee, MAX(Annee) AS Max_Annee
FROM SONEDE_DW.dbo.Dim_Temps
UNION ALL
SELECT 'SA_Ref_Gouvernorat', COUNT(*), NULL, NULL FROM SA_SONEDE.dbo.SA_Ref_Gouvernorat
UNION ALL
SELECT 'SA_Ref_District', COUNT(*), NULL, NULL FROM SA_SONEDE.dbo.SA_Ref_District;
GO
