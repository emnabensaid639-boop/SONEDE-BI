USE SONEDE_DW;
GO

CREATE INDEX IX_Fact_Analyses_Bacteriologiques_Temps_Key
ON DW.Fact_Analyses_Bacteriologiques (Temps_Key);
GO