TRUNCATE TABLE silver.core_order;

INSERT INTO silver.core_order (order_id, account_id, bank_to, account_to, amount, category)
SELECT
    order_id,
    account_id,
    TRIM(bank_to),
    TRIM(account_to),
    amount,
    CASE UPPER(ISNULL(NULLIF(TRIM(k_symbol), ''), 'n/a'))
        WHEN 'SIPO'     THEN 'Household Payment'
        WHEN 'UVER'     THEN 'Loan Payment'
        WHEN 'POJISTNE' THEN 'Insurance Payment'
        WHEN 'LEASING'  THEN 'Leasing'
        WHEN 'N/A'      THEN 'n/a'
        ELSE 'Unknown'
    END
FROM bronze.core_order;