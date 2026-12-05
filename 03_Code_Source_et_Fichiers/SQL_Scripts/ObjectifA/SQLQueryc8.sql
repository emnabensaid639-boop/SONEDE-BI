USE SONEDE_DW;
GO

ALTER TABLE DW.Fact_Analyses_Bacteriologiques
ADD CONSTRAINT FK_Fact_Analyses_Dim_Temps
FOREIGN KEY (Temps_Key)
REFERENCES DW.Dim_Temps (Temps_Key);
GO