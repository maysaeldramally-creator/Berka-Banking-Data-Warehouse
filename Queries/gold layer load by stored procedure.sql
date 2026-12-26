
USE BerkaDWH;
GO

CREATE OR ALTER PROCEDURE gold.load_gold
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET LANGUAGE English;

    BEGIN TRY

        BEGIN TRANSACTION;

        PRINT 'Starting Gold Layer Loading...';

        ------------------------------------------------
        -- 1. DELETE OLD DATA
        ------------------------------------------------

        DELETE FROM gold.fact_transactions;
        DELETE FROM gold.fact_loans;
        DELETE FROM gold.fact_orders;

        DELETE FROM gold.dim_card;
        DELETE FROM gold.dim_account;
        DELETE FROM gold.dim_customer;
        DELETE FROM gold.dim_date;
        DELETE FROM gold.dim_district;


        ------------------------------------------------
        -- 2. LOAD DIM_DISTRICT
        ------------------------------------------------

        INSERT INTO gold.dim_district
        (
            district_id,
            district_name,
            region,
            population,
            municipalities_lt_500,
            municipalities_500_1999,
            municipalities_2000_9999,
            municipalities_ge_10000,
            cities_count,
            urban_ratio_pct,
            avg_salary,
            unemployment_rate_95,
            unemployment_rate_96,
            entrepreneurs_per_1000,
            crimes_95,
            crimes_96
        )
        SELECT
            district_id,
            district_name,
            region,
            population,
            municipalities_lt_500,
            municipalities_500_1999,
            municipalities_2000_9999,
            municipalities_ge_10000,
            cities_count,
            urban_ratio_pct,
            avg_salary,
            unemployment_rate_95,
            unemployment_rate_96,
            entrepreneurs_per_1000,
            crimes_95,
            crimes_96
        FROM silver.cust_district;


        ------------------------------------------------
        -- 3. LOAD DIM_DATE
        ------------------------------------------------

        DECLARE @StartDate DATE;
        DECLARE @EndDate DATE;

        SELECT
            @StartDate = MIN(trans_date),
            @EndDate = MAX(trans_date)
        FROM silver.core_trans;

        IF @StartDate IS NULL
            THROW 50001, 'No transaction dates found in Silver.', 1;

        ;WITH DateSeries AS
        (
            SELECT @StartDate AS FullDate

            UNION ALL

            SELECT DATEADD(DAY, 1, FullDate)
            FROM DateSeries
            WHERE FullDate < @EndDate
        )

        INSERT INTO gold.dim_date
        (
            date_key,
            full_date,
            day_number,
            day_name,
            month_number,
            month_name,
            quarter_number,
            year_number,
            is_weekend
        )
        SELECT
            CONVERT(INT, CONVERT(CHAR(8), FullDate, 112)),
            FullDate,
            DAY(FullDate),
            DATENAME(WEEKDAY, FullDate),
            MONTH(FullDate),
            DATENAME(MONTH, FullDate),
            DATEPART(QUARTER, FullDate),
            YEAR(FullDate),
            CASE
                WHEN DATEDIFF(DAY, '19000101', FullDate) % 7 IN (5, 6)
                THEN 1
                ELSE 0
            END
        FROM DateSeries
        OPTION (MAXRECURSION 0);


        ------------------------------------------------
        -- 4. CHECK DIMENSION RELATIONSHIPS
        ------------------------------------------------

        IF EXISTS
        (
            SELECT 1
            FROM silver.cust_client c
            LEFT JOIN gold.dim_district d
                ON c.district_id = d.district_id
            WHERE d.district_key IS NULL
        )
            THROW 50002, 'Some customers have no matching district.', 1;


        IF EXISTS
        (
            SELECT 1
            FROM silver.core_account a
            LEFT JOIN gold.dim_district d
                ON a.district_id = d.district_id
            WHERE d.district_key IS NULL
        )
            THROW 50003, 'Some accounts have no matching district.', 1;


        ------------------------------------------------
        -- 5. LOAD DIM_CUSTOMER
        ------------------------------------------------

        INSERT INTO gold.dim_customer
        (
            client_id,
            birth_date,
            gender,
            district_key
        )
        SELECT
            c.client_id,
            c.birth_date,
            c.gender,
            d.district_key
        FROM silver.cust_client c
        LEFT JOIN gold.dim_district d
            ON c.district_id = d.district_id;


        ------------------------------------------------
        -- 6. LOAD DIM_ACCOUNT
        ------------------------------------------------

        INSERT INTO gold.dim_account
        (
            account_id,
            district_key,
            frequency,
            account_open_date
        )
        SELECT
            a.account_id,
            d.district_key,
            a.frequency,
            a.account_open_date
        FROM silver.core_account a
        LEFT JOIN gold.dim_district d
            ON a.district_id = d.district_id;


        ------------------------------------------------
        -- 7. LOAD DIM_CARD
        ------------------------------------------------

        INSERT INTO gold.dim_card
        (
            card_id,
            disp_id,
            card_type,
            issued_date,
            dwh_create_date
        )
        SELECT
            card_id,
            disp_id,
            UPPER(LTRIM(RTRIM(card_type))),
            issued_date,
            GETDATE()
        FROM silver.cust_card
        WHERE card_id IS NOT NULL;


        ------------------------------------------------
        -- 8. CHECK FACT RELATIONSHIPS
        ------------------------------------------------

        IF EXISTS
        (
            SELECT 1
            FROM silver.core_trans t
            LEFT JOIN gold.dim_account a
                ON t.account_id = a.account_id
            WHERE a.account_key IS NULL
        )
            THROW 50004, 'Some transactions have no matching account.', 1;


        IF EXISTS
        (
            SELECT 1
            FROM silver.core_loan l
            LEFT JOIN gold.dim_account a
                ON l.account_id = a.account_id
            WHERE a.account_key IS NULL
        )
            THROW 50005, 'Some loans have no matching account.', 1;


        IF EXISTS
        (
            SELECT 1
            FROM silver.core_loan l
            LEFT JOIN gold.dim_date d
                ON l.loan_date = d.full_date
            WHERE d.date_key IS NULL
        )
            THROW 50006, 'Some loan dates are missing from dim_date.', 1;


        IF EXISTS
        (
            SELECT 1
            FROM silver.core_order o
            LEFT JOIN gold.dim_account a
                ON o.account_id = a.account_id
            WHERE a.account_key IS NULL
        )
            THROW 50007, 'Some orders have no matching account.', 1;


        ------------------------------------------------
        -- 9. LOAD FACT_TRANSACTIONS
        ------------------------------------------------

        INSERT INTO gold.fact_transactions
        (
            trans_id,
            account_key,
            date_key,
            direction,
            operation,
            category,
            amount,
            signed_amount,
            balance,
            counterparty_bank,
            counterparty_account,
            dwh_create_date
        )
        SELECT
            t.trans_id,
            a.account_key,
            d.date_key,
            t.direction,
            t.operation,
            t.category,
            t.amount,
            t.signed_amount,
            t.balance,
            t.counterparty_bank,
            t.counterparty_account,
            GETDATE()
        FROM silver.core_trans t
        INNER JOIN gold.dim_account a
            ON t.account_id = a.account_id
        INNER JOIN gold.dim_date d
            ON t.trans_date = d.full_date;


        ------------------------------------------------
        -- 10. LOAD FACT_LOANS
        ------------------------------------------------

        INSERT INTO gold.fact_loans
        (
            loan_id,
            account_key,
            date_key,
            amount,
            duration_months,
            dwh_create_date
        )
        SELECT
            l.loan_id,
            a.account_key,
            d.date_key,
            l.amount,
            l.duration_months,
            GETDATE()
        FROM silver.core_loan l
        INNER JOIN gold.dim_account a
            ON l.account_id = a.account_id
        INNER JOIN gold.dim_date d
            ON l.loan_date = d.full_date;


        ------------------------------------------------
        -- 11. LOAD FACT_ORDERS
        ------------------------------------------------

        INSERT INTO gold.fact_orders
        (
            order_id,
            account_key,
            bank_to,
            account_to,
            amount,
            category,
            dwh_create_date
        )
        SELECT
            o.order_id,
            a.account_key,
            o.bank_to,
            o.account_to,
            o.amount,
            o.category,
            GETDATE()
        FROM silver.core_order o
        INNER JOIN gold.dim_account a
            ON o.account_id = a.account_id;


        ------------------------------------------------
        -- 12. COMMIT TRANSACTION
        ------------------------------------------------

        COMMIT TRANSACTION;

        PRINT 'Gold Layer Loaded Successfully!';


        ------------------------------------------------
        -- 13. RETURN ROW COUNTS
        ------------------------------------------------

        SELECT 'dim_district' AS table_name,
               COUNT(*) AS total_rows FROM gold.dim_district

        UNION ALL

        SELECT 'dim_date', COUNT(*) FROM gold.dim_date

        UNION ALL

        SELECT 'dim_customer', COUNT(*) FROM gold.dim_customer

        UNION ALL

        SELECT 'dim_account', COUNT(*) FROM gold.dim_account

        UNION ALL

        SELECT 'dim_card', COUNT(*) FROM gold.dim_card

        UNION ALL

        SELECT 'fact_transactions', COUNT(*) FROM gold.fact_transactions

        UNION ALL

        SELECT 'fact_loans', COUNT(*) FROM gold.fact_loans

        UNION ALL

        SELECT 'fact_orders', COUNT(*) FROM gold.fact_orders;

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        PRINT 'Error occurred while loading Gold Layer.';

        THROW;

    END CATCH

END;
GO



USE BerkaDWH;
GO

EXEC gold.load_gold;
GO