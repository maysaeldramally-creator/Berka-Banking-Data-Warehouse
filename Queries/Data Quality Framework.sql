USE BerkaDWH;
GO

IF OBJECT_ID('etl.data_quality_results', 'U') IS NULL
BEGIN
    CREATE TABLE etl.data_quality_results
    (
        test_id INT IDENTITY(1,1) PRIMARY KEY,
        test_name NVARCHAR(150) NOT NULL,
        table_name NVARCHAR(128) NOT NULL,
        layer_name NVARCHAR(20) NOT NULL,
        test_time DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
        status NVARCHAR(20) NOT NULL,
        failed_rows BIGINT NOT NULL DEFAULT 0,
        details NVARCHAR(MAX) NULL
    );
END;
GO





USE BerkaDWH;
GO

CREATE OR ALTER PROCEDURE etl.check_duplicates
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @DuplicateCount BIGINT;

    -- 1. District
    SELECT @DuplicateCount = COUNT(*)
    FROM (
        SELECT district_id
        FROM silver.cust_district
        GROUP BY district_id
        HAVING COUNT(*) > 1
    ) AS D;

    INSERT INTO etl.data_quality_results
    (test_name, table_name, layer_name, status, failed_rows, details)
    VALUES
    ('Duplicate Check', 'cust_district', 'Silver',
     CASE WHEN @DuplicateCount = 0 THEN 'Passed' ELSE 'Failed' END,
     @DuplicateCount, 'Checking duplicate district_id');

    -- 2. Account
    SELECT @DuplicateCount = COUNT(*)
    FROM (
        SELECT account_id
        FROM silver.core_account
        GROUP BY account_id
        HAVING COUNT(*) > 1
    ) AS D;

    INSERT INTO etl.data_quality_results
    VALUES
    ('Duplicate Check', 'core_account', 'Silver', DEFAULT,
     CASE WHEN @DuplicateCount = 0 THEN 'Passed' ELSE 'Failed' END,
     @DuplicateCount, 'Checking duplicate account_id');

    -- 3. Client
    SELECT @DuplicateCount = COUNT(*)
    FROM (
        SELECT client_id
        FROM silver.cust_client
        GROUP BY client_id
        HAVING COUNT(*) > 1
    ) AS D;

    INSERT INTO etl.data_quality_results
    (test_name, table_name, layer_name, status, failed_rows, details)
    VALUES
    ('Duplicate Check', 'cust_client', 'Silver',
     CASE WHEN @DuplicateCount = 0 THEN 'Passed' ELSE 'Failed' END,
     @DuplicateCount, 'Checking duplicate client_id');

    -- 4. Disposition
    SELECT @DuplicateCount = COUNT(*)
    FROM (
        SELECT disp_id
        FROM silver.cust_disp
        GROUP BY disp_id
        HAVING COUNT(*) > 1
    ) AS D;

    INSERT INTO etl.data_quality_results
    (test_name, table_name, layer_name, status, failed_rows, details)
    VALUES
    ('Duplicate Check', 'cust_disp', 'Silver',
     CASE WHEN @DuplicateCount = 0 THEN 'Passed' ELSE 'Failed' END,
     @DuplicateCount, 'Checking duplicate disp_id');

    -- 5. Card
    SELECT @DuplicateCount = COUNT(*)
    FROM (
        SELECT card_id
        FROM silver.cust_card
        GROUP BY card_id
        HAVING COUNT(*) > 1
    ) AS D;

    INSERT INTO etl.data_quality_results
    (test_name, table_name, layer_name, status, failed_rows, details)
    VALUES
    ('Duplicate Check', 'cust_card', 'Silver',
     CASE WHEN @DuplicateCount = 0 THEN 'Passed' ELSE 'Failed' END,
     @DuplicateCount, 'Checking duplicate card_id');

    -- 6. Order
    SELECT @DuplicateCount = COUNT(*)
    FROM (
        SELECT order_id
        FROM silver.core_order
        GROUP BY order_id
        HAVING COUNT(*) > 1
    ) AS D;

    INSERT INTO etl.data_quality_results
    (test_name, table_name, layer_name, status, failed_rows, details)
    VALUES
    ('Duplicate Check', 'core_order', 'Silver',
     CASE WHEN @DuplicateCount = 0 THEN 'Passed' ELSE 'Failed' END,
     @DuplicateCount, 'Checking duplicate order_id');

    -- 7. Loan
    SELECT @DuplicateCount = COUNT(*)
    FROM (
        SELECT loan_id
        FROM silver.core_loan
        GROUP BY loan_id
        HAVING COUNT(*) > 1
    ) AS D;

    INSERT INTO etl.data_quality_results
    (test_name, table_name, layer_name, status, failed_rows, details)
    VALUES
    ('Duplicate Check', 'core_loan', 'Silver',
     CASE WHEN @DuplicateCount = 0 THEN 'Passed' ELSE 'Failed' END,
     @DuplicateCount, 'Checking duplicate loan_id');

    -- 8. Transaction
    SELECT @DuplicateCount = COUNT(*)
    FROM (
        SELECT trans_id
        FROM silver.core_trans
        GROUP BY trans_id
        HAVING COUNT(*) > 1
    ) AS D;

    INSERT INTO etl.data_quality_results
    (test_name, table_name, layer_name, status, failed_rows, details)
    VALUES
    ('Duplicate Check', 'core_trans', 'Silver',
     CASE WHEN @DuplicateCount = 0 THEN 'Passed' ELSE 'Failed' END,
     @DuplicateCount, 'Checking duplicate trans_id');
END;
GO




EXEC etl.check_duplicates;
GO

SELECT *
FROM etl.data_quality_results
ORDER BY test_id;