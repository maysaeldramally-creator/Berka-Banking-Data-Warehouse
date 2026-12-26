USE BerkaDWH;
GO

ALTER TABLE gold.dim_card
ADD
    customer_key INT,
    account_key INT;
GO

UPDATE c
SET
    c.customer_key = cu.customer_key,
    c.account_key = a.account_key
FROM gold.dim_card c
INNER JOIN silver.cust_disp d
    ON c.disp_id = d.disp_id
INNER JOIN gold.dim_customer cu
    ON d.client_id = cu.client_id
INNER JOIN gold.dim_account a
    ON d.account_id = a.account_id;
GO


ALTER TABLE gold.dim_card
ADD CONSTRAINT FK_dim_card_customer
FOREIGN KEY (customer_key)
REFERENCES gold.dim_customer(customer_key);
GO

ALTER TABLE gold.dim_card
ADD CONSTRAINT FK_dim_card_account
FOREIGN KEY (account_key)
REFERENCES gold.dim_account(account_key);
GO


SELECT
    COUNT(*) AS total_cards,
    SUM(CASE WHEN customer_key IS NULL THEN 1 ELSE 0 END)
        AS missing_customers,
    SUM(CASE WHEN account_key IS NULL THEN 1 ELSE 0 END)
        AS missing_accounts
FROM gold.dim_card;