-- vider les tableau pour eviter occurence de donnees
USE SONEDE_DW;
GO

TRUNCATE TABLE SA_SONEDE.Stg_Analyses_Bacteriologiques;
TRUNCATE TABLE DW.Fact_Analyses_Bacteriologiques;
GO