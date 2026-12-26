USE BerkaDWH;
GO

ALTER TABLE gold.fact_transactions
ADD CONSTRAINT FK_fact_transactions_account
FOREIGN KEY (account_key)
REFERENCES gold.dim_account(account_key);
GO

ALTER TABLE gold.fact_transactions
ADD CONSTRAINT FK_fact_transactions_date
FOREIGN KEY (date_key)
REFERENCES gold.dim_date(date_key);
GO

ALTER TABLE gold.fact_loans
ADD CONSTRAINT FK_fact_loans_account
FOREIGN KEY (account_key)
REFERENCES gold.dim_account(account_key);
GO

ALTER TABLE gold.fact_loans
ADD CONSTRAINT FK_fact_loans_date
FOREIGN KEY (date_key)
REFERENCES gold.dim_date(date_key);
GO

ALTER TABLE gold.fact_orders
ADD CONSTRAINT FK_fact_orders_account
FOREIGN KEY (account_key)
REFERENCES gold.dim_account(account_key);
GO