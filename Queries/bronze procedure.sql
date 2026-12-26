USE BerkaDWH;
GO

CREATE OR ALTER PROCEDURE bronze.load_bronze
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        PRINT 'Starting Bronze Layer Loading...';

        TRUNCATE TABLE bronze.core_account;
        BULK INSERT bronze.core_account
        FROM 'C:\Users\Mysa\Desktop\Banking Project\account.csv'
        WITH (
            FORMAT = 'CSV',
            FIELDQUOTE = '"',
            FIELDTERMINATOR = ';',
            FIRSTROW = 2,
            TABLOCK
        );

        TRUNCATE TABLE bronze.core_trans;
        BULK INSERT bronze.core_trans
        FROM 'C:\Users\Mysa\Desktop\Banking Project\trans.csv'
        WITH (
            FORMAT = 'CSV',
            FIELDQUOTE = '"',
            FIELDTERMINATOR = ';',
            FIRSTROW = 2,
            TABLOCK
        );

        TRUNCATE TABLE bronze.cust_district;
        BULK INSERT bronze.cust_district
        FROM 'C:\Users\Mysa\Desktop\Banking Project\district.csv'
        WITH (
            FORMAT = 'CSV',
            FIELDQUOTE = '"',
            FIELDTERMINATOR = ';',
            FIRSTROW = 2,
            TABLOCK
        );

        TRUNCATE TABLE bronze.core_loan;
        BULK INSERT bronze.core_loan
        FROM 'C:\Users\Mysa\Desktop\Banking Project\loan.csv'
        WITH (
            FORMAT = 'CSV',
            FIELDQUOTE = '"',
            FIELDTERMINATOR = ';',
            FIRSTROW = 2,
            TABLOCK
        );

        TRUNCATE TABLE bronze.core_order;
        BULK INSERT bronze.core_order
        FROM 'C:\Users\Mysa\Desktop\Banking Project\order.csv'
        WITH (
            FORMAT = 'CSV',
            FIELDQUOTE = '"',
            FIELDTERMINATOR = ';',
            FIRSTROW = 2,
            TABLOCK
        );

        TRUNCATE TABLE bronze.cust_client;
        BULK INSERT bronze.cust_client
        FROM 'C:\Users\Mysa\Desktop\Banking Project\client.csv'
        WITH (
            FORMAT = 'CSV',
            FIELDQUOTE = '"',
            FIELDTERMINATOR = ';',
            FIRSTROW = 2,
            TABLOCK
        );

        TRUNCATE TABLE bronze.cust_disp;
        BULK INSERT bronze.cust_disp
        FROM 'C:\Users\Mysa\Desktop\Banking Project\disp.csv'
        WITH (
            FORMAT = 'CSV',
            FIELDQUOTE = '"',
            FIELDTERMINATOR = ';',
            FIRSTROW = 2,
            TABLOCK
        );

        TRUNCATE TABLE bronze.cust_card;
        BULK INSERT bronze.cust_card
        FROM 'C:\Users\Mysa\Desktop\Banking Project\card.csv'
        WITH (
            FORMAT = 'CSV',
            FIELDQUOTE = '"',
            FIELDTERMINATOR = ';',
            FIRSTROW = 2,
            TABLOCK
        );

        COMMIT TRANSACTION;

        PRINT 'Bronze Layer Loaded Successfully!';

        SELECT 'core_account' AS table_name, COUNT(*) AS total_rows
        FROM bronze.core_account
        UNION ALL
        SELECT 'core_trans', COUNT(*) FROM bronze.core_trans
        UNION ALL
        SELECT 'cust_district', COUNT(*) FROM bronze.cust_district
        UNION ALL
        SELECT 'core_loan', COUNT(*) FROM bronze.core_loan
        UNION ALL
        SELECT 'core_order', COUNT(*) FROM bronze.core_order
        UNION ALL
        SELECT 'cust_client', COUNT(*) FROM bronze.cust_client
        UNION ALL
        SELECT 'cust_disp', COUNT(*) FROM bronze.cust_disp
        UNION ALL
        SELECT 'cust_card', COUNT(*) FROM bronze.cust_card;

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        PRINT 'Bronze Loading Failed!';

        THROW;

    END CATCH
END;
GO

USE BerkaDWH;
GO

EXEC bronze.load_bronze;

