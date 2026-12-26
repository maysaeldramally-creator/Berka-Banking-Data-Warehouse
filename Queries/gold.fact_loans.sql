CREATE TABLE gold.fact_loans
(
    loan_key INT IDENTITY(1,1) PRIMARY KEY,
    loan_id INT,
    account_key INT,
    date_key INT,
    amount DECIMAL(18,2),
    duration_months INT,
    dwh_create_date DATETIME2
);


-- Clear existing data
TRUNCATE TABLE gold.fact_loans;

-- Load data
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
    CONVERT(INT, FORMAT(l.loan_date, 'yyyyMMdd')),
    l.amount,
    l.duration_months,
    GETDATE()
FROM silver.core_loan l
LEFT JOIN gold.dim_account a
    ON l.account_id = a.account_id;

