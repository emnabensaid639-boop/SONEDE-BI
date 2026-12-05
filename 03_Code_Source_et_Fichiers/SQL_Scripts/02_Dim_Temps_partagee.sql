/* =====================================================================
   02_Dim_Temps_partagee.sql  -  Dimension Temps COMMUNE a toute l'equipe
   A executer UNE SEULE FOIS par une seule personne (puis commit Git).
   Granularite : 1 ligne par jour, du 2000-01-01 au 2030-12-31.
   ===================================================================== */
IF DB_ID('SONEDE_DW') IS NULL CREATE DATABASE SONEDE_DW;
GO
USE SONEDE_DW;
GO

/* ATTENTION : si Dim_Temps existe deja (creee par un coequipier), N'EXECUTE PAS ce script. */

CREATE TABLE dbo.Dim_Temps (
    Temps_Key          INT          NOT NULL PRIMARY KEY,   -- AAAAMMJJ (ex. 20240901)
    Date_Complete      DATE         NOT NULL UNIQUE,
    Annee              SMALLINT     NOT NULL,
    Trimestre          TINYINT      NOT NULL,
    Mois               TINYINT      NOT NULL,
    Nom_Mois           NVARCHAR(20) NOT NULL,
    Annee_Mois         CHAR(7)      NOT NULL,               -- ex. 2024-09
    Annee_Hydrologique CHAR(9)      NOT NULL                -- 1er sept. -> 31 aout, ex. 2023-2024
);
GO

;WITH d AS (
    SELECT CAST('2000-01-01' AS DATE) AS dt
    UNION ALL
    SELECT DATEADD(DAY, 1, dt) FROM d WHERE dt < '2030-12-31'
)
INSERT INTO dbo.Dim_Temps
SELECT  YEAR(dt) * 10000 + MONTH(dt) * 100 + DAY(dt),
        dt,
        YEAR(dt),
        DATEPART(QUARTER, dt),
        MONTH(dt),
        FORMAT(dt, 'MMMM', 'fr-FR'),
        FORMAT(dt, 'yyyy-MM'),
        CASE WHEN MONTH(dt) >= 9
             THEN CONCAT(YEAR(dt), '-', YEAR(dt) + 1)
             ELSE CONCAT(YEAR(dt) - 1, '-', YEAR(dt)) END
FROM d
OPTION (MAXRECURSION 0);
GO

SELECT COUNT(*) AS Nb_Jours, MIN(Date_Complete) AS Debut, MAX(Date_Complete) AS Fin FROM dbo.Dim_Temps;
-- attendu : 11323 jours, 2000-01-01 -> 2030-12-31
SELECT * FROM dbo.Dim_Temps WHERE Temps_Key IN (20240831, 20240901);
-- attendu : Annee_Hydrologique = 2023-2024 puis 2024-2025
