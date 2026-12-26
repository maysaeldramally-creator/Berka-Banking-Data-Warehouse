/*
=========================================================
Script   : ddl_silver.sql
Purpose  : Creates the 8 Silver tables (clean, standardized data).
Note     : Same tables as Bronze, but with proper data types
           (DATE instead of YYMMDD numbers), readable column names,
           and a technical column dwh_create_date.
Warning  : Drops each table first if it already exists.
=========================================================
*/
USE BerkaDWH;
GO

IF OBJECT_ID('silver.core_account','U') IS NOT NULL DROP TABLE silver.core_account;
CREATE TABLE silver.core_account (
    account_id        INT,
    district_id       INT,
    frequency         NVARCHAR(30),
    account_open_date DATE,
    dwh_create_date   DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID('silver.core_trans','U') IS NOT NULL DROP TABLE silver.core_trans;
CREATE TABLE silver.core_trans (
    trans_id              INT,
    account_id            INT,
    trans_date            DATE,
    direction             NVARCHAR(10),   -- Credit / Debit
    operation             NVARCHAR(30),
    category              NVARCHAR(30),
    amount                DECIMAL(12,2),
    signed_amount         DECIMAL(12,2),  -- موجب للـ Credit وسالب للـ Debit
    balance               DECIMAL(12,2),
    counterparty_bank     NVARCHAR(10),
    counterparty_account  NVARCHAR(20),
    dwh_create_date       DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID('silver.core_loan','U') IS NOT NULL DROP TABLE silver.core_loan;
CREATE TABLE silver.core_loan (
    loan_id          INT,
    account_id       INT,
    loan_date        DATE,
    amount           DECIMAL(12,2),
    duration_months  INT,
    monthly_payment  DECIMAL(12,2),
    status           NVARCHAR(5),
    status_desc      NVARCHAR(50),
    dwh_create_date  DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID('silver.core_order','U') IS NOT NULL DROP TABLE silver.core_order;
CREATE TABLE silver.core_order (
    order_id         INT,
    account_id       INT,
    bank_to          NVARCHAR(10),
    account_to       NVARCHAR(20),
    amount           DECIMAL(12,2),
    category         NVARCHAR(30),
    dwh_create_date  DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID('silver.cust_client','U') IS NOT NULL DROP TABLE silver.cust_client;
CREATE TABLE silver.cust_client (
    client_id        INT,
    birth_date       DATE,
    gender           NVARCHAR(10),
    district_id      INT,
    dwh_create_date  DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID('silver.cust_disp','U') IS NOT NULL DROP TABLE silver.cust_disp;
CREATE TABLE silver.cust_disp (
    disp_id          INT,
    client_id        INT,
    account_id       INT,
    disp_role        NVARCHAR(20),   -- Owner / Disponent
    dwh_create_date  DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID('silver.cust_card','U') IS NOT NULL DROP TABLE silver.cust_card;
CREATE TABLE silver.cust_card (
    card_id          INT,
    disp_id          INT,
    card_type        NVARCHAR(20),
    issued_date      DATE,
    dwh_create_date  DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID('silver.cust_district','U') IS NOT NULL DROP TABLE silver.cust_district;
CREATE TABLE silver.cust_district (
    district_id                INT,
    district_name              NVARCHAR(50),
    region                     NVARCHAR(50),
    population                 INT,
    municipalities_lt_500      INT,
    municipalities_500_1999    INT,
    municipalities_2000_9999   INT,
    municipalities_ge_10000    INT,
    cities_count               INT,
    urban_ratio_pct            DECIMAL(5,1),
    avg_salary                 INT,
    unemployment_rate_95       DECIMAL(5,2),
    unemployment_rate_96       DECIMAL(5,2),
    entrepreneurs_per_1000     INT,
    crimes_95                  INT,
    crimes_96                  INT,
    dwh_create_date            DATETIME2 DEFAULT GETDATE()
);
GO

TRUNCATE TABLE silver.core_account;

INSERT INTO silver.core_account (account_id, district_id, frequency, account_open_date)
SELECT
    account_id,
    district_id,
    CASE TRIM(frequency)
        WHEN 'POPLATEK MESICNE'   THEN 'Monthly'
        WHEN 'POPLATEK TYDNE'     THEN 'Weekly'
        WHEN 'POPLATEK PO OBRATU' THEN 'After Transaction'
        ELSE 'n/a'
    END,
    DATEFROMPARTS(1900 + [date] / 10000, ([date] / 100) % 100, [date] % 100)
FROM bronze.core_account;




SELECT 'row count' AS test, 4500 AS expected, COUNT(*) AS actual,
       CASE WHEN COUNT(*) = 4500 THEN 'OK' ELSE 'FAIL' END AS result
FROM silver.core_account
UNION ALL
SELECT 'Monthly',  4167, COUNT(*), CASE WHEN COUNT(*) = 4167 THEN 'OK' ELSE 'FAIL' END
FROM silver.core_account WHERE frequency = 'Monthly'
UNION ALL
SELECT 'Weekly',   240,  COUNT(*), CASE WHEN COUNT(*) = 240  THEN 'OK' ELSE 'FAIL' END
FROM silver.core_account WHERE frequency = 'Weekly'
UNION ALL
SELECT 'After Transaction', 93, COUNT(*), CASE WHEN COUNT(*) = 93 THEN 'OK' ELSE 'FAIL' END
FROM silver.core_account WHERE frequency = 'After Transaction'
UNION ALL
SELECT 'unknown frequency (n/a)', 0, COUNT(*), CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'FAIL' END
FROM silver.core_account WHERE frequency = 'n/a';

SELECT MIN(account_open_date) AS first_date, MAX(account_open_date) AS last_date
FROM silver.core_account;