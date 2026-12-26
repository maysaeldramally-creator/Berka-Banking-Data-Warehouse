
USE BerkaDWH;
GO

-- Create ETL schema if it does not exist
IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'etl'
)
BEGIN
    EXEC('CREATE SCHEMA etl');
END;
GO

CREATE OR ALTER PROCEDURE etl.load_data_warehouse
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        PRINT '================================';
        PRINT 'Starting Data Warehouse ETL';
        PRINT '================================';

        --------------------------------
        -- 1. Load Bronze Layer
        --------------------------------

        PRINT 'Loading Bronze Layer...';

        EXEC bronze.load_bronze;

        PRINT 'Bronze Layer Completed Successfully';


        --------------------------------
        -- 2. Load Silver Layer
        --------------------------------

        PRINT 'Loading Silver Layer...';

        EXEC silver.load_silver;

        PRINT 'Silver Layer Completed Successfully';


        --------------------------------
        -- 3. Load Gold Layer
        --------------------------------

        PRINT 'Loading Gold Layer...';

        EXEC gold.load_gold;

        PRINT 'Gold Layer Completed Successfully';


        --------------------------------
        -- Pipeline Completed
        --------------------------------

        PRINT '================================';
        PRINT 'ETL Pipeline Completed Successfully!';
        PRINT '================================';

    END TRY

    BEGIN CATCH

        PRINT '================================';
        PRINT 'ETL Pipeline Failed!';
        PRINT ERROR_MESSAGE();
        PRINT '================================';

        THROW;

    END CATCH

END;
GO








USE BerkaDWH;
GO

EXEC etl.load_data_warehouse;
GO



USE BerkaDWH;
GO

SELECT 'Bronze' AS layer_name,
       'core_account' AS table_name,
       COUNT(*) AS total_rows
FROM bronze.core_account

UNION ALL
SELECT 'Silver', 'core_account', COUNT(*)
FROM silver.core_account

UNION ALL
SELECT 'Gold', 'dim_account', COUNT(*)
FROM gold.dim_account

UNION ALL
SELECT 'Bronze', 'core_trans', COUNT(*)
FROM bronze.core_trans

UNION ALL
SELECT 'Silver', 'core_trans', COUNT(*)
FROM silver.core_trans

UNION ALL
SELECT 'Gold', 'fact_transactions', COUNT(*)
FROM gold.fact_transactions;