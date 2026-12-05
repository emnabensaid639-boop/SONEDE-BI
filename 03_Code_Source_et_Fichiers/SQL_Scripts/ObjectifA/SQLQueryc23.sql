USE SONEDE_DW;
GO

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(Temps_Key) AS Rows_With_Temps_Key,
    COUNT(*) - COUNT(Temps_Key) AS Rows_Without_Temps_Key
FROM DW.Fact_Analyses_Bacteriologiques;