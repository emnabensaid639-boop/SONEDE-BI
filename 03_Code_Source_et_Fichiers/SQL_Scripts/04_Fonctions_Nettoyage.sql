/* =====================================================================
   04_Fonctions_Nettoyage.sql  -  a executer dans SA_SONEDE (staging)
   fn_Nombre : transforme un texte du staging en nombre.
     '1 629,845'  ->  1629.845     (espaces normaux, insecables, virgule decimale)
     '26.72541'   ->  26.72541
     '-' , '' , 'n.d.'  ->  NULL   (jamais 0 : NULL = non renseigne)
   ===================================================================== */
USE SA_SONEDE;
GO

CREATE OR ALTER FUNCTION dbo.fn_Nombre (@t NVARCHAR(100))
RETURNS DECIMAL(18,6)
AS
BEGIN
    RETURN TRY_CAST(
             NULLIF(
               REPLACE(REPLACE(REPLACE(REPLACE(LTRIM(RTRIM(@t)),
                       NCHAR(8239), N''),     -- espace fine insecable
                       NCHAR(160),  N''),     -- espace insecable
                       N' ',        N''),     -- espace normal (separateur de milliers)
                       N',',        N'.'),    -- virgule decimale -> point
               N'')
           AS DECIMAL(18,6));
END;
GO

/* Tests : attendu 1629.845000 | 15.426000 | NULL | NULL | 26.725410 */
SELECT dbo.fn_Nombre(N'1 629,845') AS T1,
       dbo.fn_Nombre(N'15,426')    AS T2,
       dbo.fn_Nombre(N'-')         AS T3,
       dbo.fn_Nombre(N'')          AS T4,
       dbo.fn_Nombre(N'26.72541')  AS T5;
