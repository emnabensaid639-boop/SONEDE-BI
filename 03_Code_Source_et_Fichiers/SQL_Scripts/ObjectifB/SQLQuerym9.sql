USE SONEDE_DW;
GO

ALTER TABLE DW.Fact_Taux_Branchement_Menages
ADD CONSTRAINT FK_Fact_Taux_Branchement_Dim_Temps
FOREIGN KEY (Temps_Key)
REFERENCES DW.Dim_Temps (Temps_Key);
GO