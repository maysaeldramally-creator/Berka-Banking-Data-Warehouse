
USE BerkaDWH;
GO

IF OBJECT_ID('etl.load_log', 'U') IS NULL
BEGIN
    CREATE TABLE etl.load_log
    (
        log_id INT IDENTITY(1,1) PRIMARY KEY,
        procedure_name NVARCHAR(100),
        start_time DATETIME2,
        end_time DATETIME2,
        duration_seconds INT,
        status NVARCHAR(20),
        error_message NVARCHAR(MAX)
    );
END;
GO




USE BerkaDWH;
GO

CREATE OR ALTER PROCEDURE etl.load_data_warehouse
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @StartTime DATETIME2 = GETDATE();
    DECLARE @EndTime DATETIME2;
    DECLARE @ErrorMessage NVARCHAR(MAX);

    BEGIN TRY

        PRINT 'Starting Data Warehouse ETL';

        --------------------------------
        -- Load Bronze
        --------------------------------

        PRINT 'Loading Bronze Layer...';

        EXEC bronze.load_bronze;

        PRINT 'Bronze Completed Successfully';

        --------------------------------
        -- Load Silver
        --------------------------------

        PRINT 'Loading Silver Layer...';

        EXEC silver.load_silver;

        PRINT 'Silver Completed Successfully';

        --------------------------------
        -- Load Gold
        --------------------------------

        PRINT 'Loading Gold Layer...';

        EXEC gold.load_gold;

        PRINT 'Gold Completed Successfully';

        --------------------------------
        -- Log Success
        --------------------------------

        SET @EndTime = GETDATE();

        INSERT INTO etl.load_log
        (
            procedure_name,
            start_time,
            end_time,
            duration_seconds,
            status,
            error_message
        )
        VALUES
        (
            'etl.load_data_warehouse',
            @StartTime,
            @EndTime,
            DATEDIFF(SECOND, @StartTime, @EndTime),
            'Success',
            NULL
        );

        PRINT 'ETL Pipeline Completed Successfully';

    END TRY

    BEGIN CATCH

        SET @EndTime = GETDATE();
        SET @ErrorMessage = ERROR_MESSAGE();

        --------------------------------
        -- Log Failure
        --------------------------------

        INSERT INTO etl.load_log
        (
            procedure_name,
            start_time,
            end_time,
            duration_seconds,
            status,
            error_message
        )
        VALUES
        (
            'etl.load_data_warehouse',
            @StartTime,
            @EndTime,
            DATEDIFF(SECOND, @StartTime, @EndTime),
            'Failed',
            @ErrorMessage
        );

        PRINT 'ETL Pipeline Failed!';
        PRINT @ErrorMessage;

        THROW;

    END CATCH
END;
GO




EXEC etl.load_data_warehouse;


SELECT *
FROM etl.load_log
ORDER BY log_id DESC;