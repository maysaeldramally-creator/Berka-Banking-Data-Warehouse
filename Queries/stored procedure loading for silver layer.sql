
USE BerkaDWH;
GO

CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        PRINT 'Starting Silver Layer Loading...';

        -- 1. Load District
        TRUNCATE TABLE silver.cust_district;

        INSERT INTO silver.cust_district
        (
            district_id, district_name, region, population,
            municipalities_lt_500, municipalities_500_1999,
            municipalities_2000_9999, municipalities_ge_10000,
            cities_count, urban_ratio_pct, avg_salary,
            unemployment_rate_95, unemployment_rate_96,
            entrepreneurs_per_1000, crimes_95, crimes_96,
            dwh_create_date
        )
        SELECT
            A1,
            LTRIM(RTRIM(A2)),
            LTRIM(RTRIM(A3)),
            A4, A5, A6, A7, A8, A9, A10, A11,
            TRY_CONVERT(DECIMAL(10,2), NULLIF(LTRIM(RTRIM(A12)), '?')),
            TRY_CONVERT(DECIMAL(10,2), NULLIF(LTRIM(RTRIM(A13)), '?')),
            A14,
            TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(CAST(A15 AS NVARCHAR(50)))), '?')),
            A16,
            GETDATE()
        FROM bronze.cust_district
        WHERE A1 IS NOT NULL
          AND NULLIF(LTRIM(RTRIM(A2)), '') IS NOT NULL;


        -- 2. Load Account
        TRUNCATE TABLE silver.core_account;

        INSERT INTO silver.core_account
        (account_id, district_id, frequency, account_open_date)
        SELECT
            account_id,
            district_id,
            CASE TRIM(frequency)
                WHEN 'POPLATEK MESICNE' THEN 'Monthly'
                WHEN 'POPLATEK TYDNE' THEN 'Weekly'
                WHEN 'POPLATEK PO OBRATU' THEN 'After Transaction'
                ELSE 'n/a'
            END,
            DATEFROMPARTS(
                1900 + [date] / 10000,
                ([date] / 100) % 100,
                [date] % 100
            )
        FROM bronze.core_account;


        -- 3. Load Client
        TRUNCATE TABLE silver.cust_client;

        INSERT INTO silver.cust_client
        (client_id, birth_date, gender, district_id, dwh_create_date)
        SELECT
            TRY_CONVERT(INT, client_id),

            TRY_CONVERT(DATE,
                CONCAT(
                    '19', LEFT(birth_number, 2), '-',
                    RIGHT('0' + CAST(
                        CASE
                            WHEN TRY_CONVERT(INT, SUBSTRING(birth_number, 3, 2)) > 50
                            THEN TRY_CONVERT(INT, SUBSTRING(birth_number, 3, 2)) - 50
                            ELSE TRY_CONVERT(INT, SUBSTRING(birth_number, 3, 2))
                        END AS VARCHAR(2)), 2),
                    '-',
                    SUBSTRING(birth_number, 5, 2)
                ), 23),

            CASE
                WHEN TRY_CONVERT(INT, SUBSTRING(birth_number, 3, 2)) > 50
                THEN 'FEMALE'
                ELSE 'MALE'
            END,

            TRY_CONVERT(INT, district_id),
            GETDATE()
        FROM bronze.cust_client
        WHERE TRY_CONVERT(INT, client_id) IS NOT NULL
          AND TRY_CONVERT(INT, district_id) IS NOT NULL
          AND TRY_CONVERT(INT, SUBSTRING(birth_number, 3, 2)) IS NOT NULL
          AND TRY_CONVERT(DATE,
                CONCAT(
                    '19', LEFT(birth_number, 2), '-',
                    RIGHT('0' + CAST(
                        CASE
                            WHEN TRY_CONVERT(INT, SUBSTRING(birth_number, 3, 2)) > 50
                            THEN TRY_CONVERT(INT, SUBSTRING(birth_number, 3, 2)) - 50
                            ELSE TRY_CONVERT(INT, SUBSTRING(birth_number, 3, 2))
                        END AS VARCHAR(2)), 2),
                    '-',
                    SUBSTRING(birth_number, 5, 2)
                ), 23) IS NOT NULL;


        -- 4. Load Disposition
        TRUNCATE TABLE silver.cust_disp;

        INSERT INTO silver.cust_disp
        (disp_id, client_id, account_id, disp_role, dwh_create_date)
        SELECT
            TRY_CONVERT(INT, disp_id),
            TRY_CONVERT(INT, client_id),
            TRY_CONVERT(INT, account_id),
            UPPER(LTRIM(RTRIM(type))),
            GETDATE()
        FROM bronze.cust_disp
        WHERE TRY_CONVERT(INT, disp_id) IS NOT NULL
          AND TRY_CONVERT(INT, client_id) IS NOT NULL
          AND TRY_CONVERT(INT, account_id) IS NOT NULL
          AND UPPER(LTRIM(RTRIM(type))) IN ('OWNER', 'DISPONENT');


        -- 5. Load Card
        TRUNCATE TABLE silver.cust_card;

        INSERT INTO silver.cust_card
        (card_id, disp_id, card_type, issued_date, dwh_create_date)
        SELECT
            TRY_CONVERT(INT, card_id),
            TRY_CONVERT(INT, disp_id),
            LOWER(LTRIM(RTRIM(type))),
            TRY_CONVERT(DATE, LEFT(issued, 6), 12),
            GETDATE()
        FROM bronze.cust_card
        WHERE TRY_CONVERT(INT, card_id) IS NOT NULL
          AND TRY_CONVERT(INT, disp_id) IS NOT NULL
          AND LOWER(LTRIM(RTRIM(type))) IN ('classic', 'junior', 'gold')
          AND TRY_CONVERT(DATE, LEFT(issued, 6), 12) IS NOT NULL;


        -- 6. Load Order
        TRUNCATE TABLE silver.core_order;

        INSERT INTO silver.core_order
        (order_id, account_id, bank_to, account_to, amount, category)
        SELECT
            order_id,
            account_id,
            TRIM(bank_to),
            TRIM(account_to),
            amount,
            CASE UPPER(ISNULL(NULLIF(TRIM(k_symbol), ''), 'n/a'))
                WHEN 'SIPO' THEN 'Household Payment'
                WHEN 'UVER' THEN 'Loan Payment'
                WHEN 'POJISTNE' THEN 'Insurance Payment'
                WHEN 'LEASING' THEN 'Leasing'
                WHEN 'N/A' THEN 'n/a'
                ELSE 'Unknown'
            END
        FROM bronze.core_order;


        -- 7. Load Loan
        TRUNCATE TABLE silver.core_loan;

        INSERT INTO silver.core_loan
        (loan_id, account_id, loan_date, amount, duration_months,
         monthly_payment, status, status_desc, dwh_create_date)
        SELECT
            loan_id,
            account_id,
            DATEFROMPARTS(
                1900 + [date] / 10000,
                ([date] / 100) % 100,
                [date] % 100
            ),
            amount,
            duration,
            payments,
            UPPER(TRIM(status)),
            CASE UPPER(TRIM(status))
                WHEN 'A' THEN 'Contract finished, no problems'
                WHEN 'B' THEN 'Contract finished, loan not paid'
                WHEN 'C' THEN 'Running contract, OK so far'
                WHEN 'D' THEN 'Running contract, client in debt'
                ELSE 'n/a'
            END,
            GETDATE()
        FROM bronze.core_loan;


        -- 8. Load Transactions
        TRUNCATE TABLE silver.core_trans;

        INSERT INTO silver.core_trans
        (
            trans_id, account_id, trans_date, direction, operation,
            category, amount, signed_amount, balance,
            counterparty_bank, counterparty_account
        )
        SELECT
            trans_id,
            account_id,
            DATEFROMPARTS(
                1900 + [date] / 10000,
                ([date] / 100) % 100,
                [date] % 100
            ),
            CASE UPPER(TRIM([type]))
                WHEN 'PRIJEM' THEN 'Credit'
                WHEN 'VYDAJ' THEN 'Debit'
                WHEN 'VYBER' THEN 'Debit'
                ELSE 'Unknown'
            END,
            CASE UPPER(ISNULL(NULLIF(TRIM(operation), ''), 'n/a'))
                WHEN 'VKLAD' THEN 'Cash Deposit'
                WHEN 'PREVOD Z UCTU' THEN 'Incoming Transfer'
                WHEN 'VYBER' THEN 'Cash Withdrawal'
                WHEN 'PREVOD NA UCET' THEN 'Outgoing Transfer'
                WHEN 'VYBER KARTOU' THEN 'Card Withdrawal'
                WHEN 'N/A' THEN 'n/a'
                ELSE 'Unknown'
            END,
            CASE UPPER(ISNULL(NULLIF(TRIM(k_symbol), ''), 'n/a'))
                WHEN 'UROK' THEN 'Interest Credited'
                WHEN 'SANKC. UROK' THEN 'Sanction Interest'
                WHEN 'SLUZBY' THEN 'Statement Fee'
                WHEN 'SIPO' THEN 'Household Payment'
                WHEN 'DUCHOD' THEN 'Old-Age Pension'
                WHEN 'POJISTNE' THEN 'Insurance Payment'
                WHEN 'UVER' THEN 'Loan Payment'
                WHEN 'N/A' THEN 'n/a'
                ELSE 'Unknown'
            END,
            amount,
            CASE UPPER(TRIM([type]))
                WHEN 'PRIJEM' THEN amount
                WHEN 'VYDAJ' THEN -amount
                WHEN 'VYBER' THEN -amount
            END,
            balance,
            NULLIF(TRIM(bank), ''),
            NULLIF(NULLIF(TRIM(account), ''), '0')
        FROM bronze.core_trans;


        COMMIT TRANSACTION;

        PRINT 'Silver Layer Loaded Successfully.';

        -- Loading summary
        SELECT 'cust_district' AS table_name, COUNT(*) AS total_rows FROM silver.cust_district
        UNION ALL SELECT 'core_account', COUNT(*) FROM silver.core_account
        UNION ALL SELECT 'cust_client', COUNT(*) FROM silver.cust_client
        UNION ALL SELECT 'cust_disp', COUNT(*) FROM silver.cust_disp
        UNION ALL SELECT 'cust_card', COUNT(*) FROM silver.cust_card
        UNION ALL SELECT 'core_order', COUNT(*) FROM silver.core_order
        UNION ALL SELECT 'core_loan', COUNT(*) FROM silver.core_loan
        UNION ALL SELECT 'core_trans', COUNT(*) FROM silver.core_trans;

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH
END;
GO




USE BerkaDWH;
GO

SELECT
    'core_account' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT account_id) AS unique_ids
FROM silver.core_account

UNION ALL

SELECT
    'core_trans',
    COUNT(*),
    COUNT(DISTINCT trans_id)
FROM silver.core_trans

UNION ALL

SELECT
    'core_loan',
    COUNT(*),
    COUNT(DISTINCT loan_id)
FROM silver.core_loan

UNION ALL

SELECT
    'core_order',
    COUNT(*),
    COUNT(DISTINCT order_id)
FROM silver.core_order

UNION ALL

SELECT
    'cust_client',
    COUNT(*),
    COUNT(DISTINCT client_id)
FROM silver.cust_client

UNION ALL

SELECT
    'cust_disp',
    COUNT(*),
    COUNT(DISTINCT disp_id)
FROM silver.cust_disp

UNION ALL

SELECT
    'cust_card',
    COUNT(*),
    COUNT(DISTINCT card_id)
FROM silver.cust_card

UNION ALL

SELECT
    'cust_district',
    COUNT(*),
    COUNT(DISTINCT district_id)
FROM silver.cust_district;
