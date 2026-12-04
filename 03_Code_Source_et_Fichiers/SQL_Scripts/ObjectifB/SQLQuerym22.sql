SELECT TOP 1
    Log_ID,
    Package_Name,
    Start_DateTime,
    End_DateTime,
    Status,
    Rows_Staging,
    Rows_DW,
    Error_Message
FROM DW.Log_ETL_Execution
WHERE Package_Name = 'SSIS_SONEDE_Objectif_B'
ORDER BY Log_ID DESC;