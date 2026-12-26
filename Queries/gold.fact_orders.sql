CREATE TABLE gold.fact_orders
(
    order_key INT IDENTITY(1,1) PRIMARY KEY,
    order_id INT,
    account_key INT,
    bank_to NVARCHAR(10),
    account_to NVARCHAR(20),
    amount DECIMAL(18,2),
    category NVARCHAR(30),
    dwh_create_date DATETIME2
);


-- Clear existing data
TRUNCATE TABLE gold.fact_orders;

-- Load data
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
LEFT JOIN gold.dim_account a
    ON o.account_id = a.account_id;