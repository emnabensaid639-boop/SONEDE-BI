USE SONEDE_DW;
GO

SELECT
    Log_ID,
    Package_Name,
    Start_DateTime,
    End_DateTime,
    Status,
    Rows_Staging,
    Rows_DW,
    Error_Message
FROM DW.Log_ETL_Execution
ORDER BY Log_ID DESC;