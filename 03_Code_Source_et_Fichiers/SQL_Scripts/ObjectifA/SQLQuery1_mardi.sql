--creation Log_ETL_Execution

USE SONEDE_DW;
GO

CREATE TABLE DW.Log_ETL_Execution
(
    Log_ID INT IDENTITY(1,1) PRIMARY KEY,
    Package_Name NVARCHAR(200) NOT NULL,
    Start_DateTime DATETIME2 NOT NULL,
    End_DateTime DATETIME2 NULL,
    Status NVARCHAR(50) NOT NULL,
    Rows_Staging INT NULL,
    Rows_DW INT NULL,
    Error_Message NVARCHAR(1000) NULL
);
GO