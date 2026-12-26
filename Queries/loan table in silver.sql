TRUNCATE TABLE silver.core_loan;

INSERT INTO silver.core_loan
    (loan_id, account_id, loan_date, amount, duration_months, monthly_payment,
     status, status_desc, dwh_create_date)
SELECT
    loan_id,
    account_id,
    DATEFROMPARTS(1900 + [date] / 10000, ([date] / 100) % 100, [date] % 100),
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

select*FROM silver.core_loan;