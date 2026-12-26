CREATE TABLE gold.fact_transactions
(
    transaction_key BIGINT IDENTITY(1,1) PRIMARY KEY,
    trans_id INT,
    account_key INT,
    date_key INT,
    direction NVARCHAR(10),
    operation NVARCHAR(30),
    category NVARCHAR(30),
    amount DECIMAL(18,2),
    signed_amount DECIMAL(18,2),
    balance DECIMAL(18,2),
    counterparty_bank NVARCHAR(10),
    counterparty_account NVARCHAR(20),
    dwh_create_date DATETIME2
);


TRUNCATE TABLE gold.fact_transactions;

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
    CONVERT(INT, FORMAT(t.trans_date, 'yyyyMMdd')),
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
LEFT JOIN gold.dim_account a
    ON t.account_id = a.account_id;