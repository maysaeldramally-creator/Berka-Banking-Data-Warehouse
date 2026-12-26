CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
    DECLARE @start DATETIME, @end DATETIME, @batch_start DATETIME;
    BEGIN TRY
        SET @batch_start = GETDATE();
        PRINT '=========== Loading Silver Layer ===========';

        PRINT '>> silver.core_account';
        SET @start = GETDATE();
        TRUNCATE TABLE silver.core_account;
        INSERT INTO silver.core_account (account_id, district_id, frequency, account_open_date)
        SELECT account_id, district_id,
               CASE TRIM(frequency)
                   WHEN 'POPLATEK MESICNE'   THEN 'Monthly'
                   WHEN 'POPLATEK TYDNE'     THEN 'Weekly'
                   WHEN 'POPLATEK PO OBRATU' THEN 'After Transaction'
                   ELSE 'n/a'
               END,
               DATEFROMPARTS(1900 + [date] / 10000, ([date] / 100) % 100, [date] % 100)
        FROM bronze.core_account;
        SET @end = GETDATE();
        PRINT '   Duration: ' + CAST(DATEDIFF(SECOND, @start, @end) AS NVARCHAR) + ' sec';

        -- كرري نفس البلوك (PRINT + SET @start + TRUNCATE + INSERT + SET @end + PRINT)
        -- للـ 7 جداول الباقية: cust_disp, cust_card, cust_district, cust_client,
        -- core_loan, core_order, core_trans

        PRINT '=========== Silver load finished ===========';
        PRINT 'Total duration: ' + CAST(DATEDIFF(SECOND, @batch_start, GETDATE()) AS NVARCHAR) + ' sec';
    END TRY
    BEGIN CATCH
        PRINT '!!! ERROR while loading Silver !!!';
        PRINT 'Message: ' + ERROR_MESSAGE();
        PRINT 'Number : ' + CAST(ERROR_NUMBER() AS NVARCHAR);
    END CATCH
END;
GO