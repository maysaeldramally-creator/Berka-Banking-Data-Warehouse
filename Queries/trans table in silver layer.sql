TRUNCATE TABLE silver.core_trans;

INSERT INTO silver.core_trans
    (trans_id, account_id, trans_date, direction, operation, category,
     amount, signed_amount, balance, counterparty_bank, counterparty_account)
SELECT
    trans_id,
    account_id,
    DATEFROMPARTS(1900 + [date] / 10000, ([date] / 100) % 100, [date] % 100),

    CASE UPPER(TRIM([type]))
        WHEN 'PRIJEM' THEN 'Credit'
        WHEN 'VYDAJ'  THEN 'Debit'
        WHEN 'VYBER'  THEN 'Debit'
        ELSE 'Unknown'
    END,

    CASE UPPER(ISNULL(NULLIF(TRIM(operation), ''), 'n/a'))
        WHEN 'VKLAD'          THEN 'Cash Deposit'
        WHEN 'PREVOD Z UCTU'  THEN 'Incoming Transfer'
        WHEN 'VYBER'          THEN 'Cash Withdrawal'
        WHEN 'PREVOD NA UCET' THEN 'Outgoing Transfer'
        WHEN 'VYBER KARTOU'   THEN 'Card Withdrawal'
        WHEN 'N/A'            THEN 'n/a'
        ELSE 'Unknown'
    END,

    CASE UPPER(ISNULL(NULLIF(TRIM(k_symbol), ''), 'n/a'))
        WHEN 'UROK'        THEN 'Interest Credited'
        WHEN 'SANKC. UROK' THEN 'Sanction Interest'
        WHEN 'SLUZBY'      THEN 'Statement Fee'
        WHEN 'SIPO'        THEN 'Household Payment'
        WHEN 'DUCHOD'      THEN 'Old-Age Pension'
        WHEN 'POJISTNE'    THEN 'Insurance Payment'
        WHEN 'UVER'        THEN 'Loan Payment'
        WHEN 'N/A'         THEN 'n/a'
        ELSE 'Unknown'
    END,

    amount,

    CASE UPPER(TRIM([type]))
        WHEN 'PRIJEM' THEN  amount
        WHEN 'VYDAJ'  THEN -amount
        WHEN 'VYBER'  THEN -amount
    END,

    balance,
    NULLIF(TRIM(bank), ''),
    NULLIF(NULLIF(TRIM(account), ''), '0')
FROM bronze.core_trans;


SELECT 'row count' AS test, 1056320 AS expected, COUNT(*) AS actual, CASE WHEN COUNT(*) = 1056320 THEN 'OK' ELSE 'FAIL' END AS result FROM silver.core_trans
UNION ALL SELECT 'direction: Credit',  405083, COUNT(*), CASE WHEN COUNT(*) = 405083 THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE direction = 'Credit'
UNION ALL SELECT 'direction: Debit',   651237, COUNT(*), CASE WHEN COUNT(*) = 651237 THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE direction = 'Debit'
UNION ALL SELECT 'direction: Unknown', 0,      COUNT(*), CASE WHEN COUNT(*) = 0      THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE direction = 'Unknown'
UNION ALL SELECT 'op: Cash Deposit',      156743, COUNT(*), CASE WHEN COUNT(*) = 156743 THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE operation = 'Cash Deposit'
UNION ALL SELECT 'op: Incoming Transfer', 65226,  COUNT(*), CASE WHEN COUNT(*) = 65226  THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE operation = 'Incoming Transfer'
UNION ALL SELECT 'op: Cash Withdrawal',   434918, COUNT(*), CASE WHEN COUNT(*) = 434918 THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE operation = 'Cash Withdrawal'
UNION ALL SELECT 'op: Outgoing Transfer', 208283, COUNT(*), CASE WHEN COUNT(*) = 208283 THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE operation = 'Outgoing Transfer'
UNION ALL SELECT 'op: Card Withdrawal',   8036,   COUNT(*), CASE WHEN COUNT(*) = 8036   THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE operation = 'Card Withdrawal'
UNION ALL SELECT 'op: n/a',               183114, COUNT(*), CASE WHEN COUNT(*) = 183114 THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE operation = 'n/a'
UNION ALL SELECT 'op: Unknown',           0,      COUNT(*), CASE WHEN COUNT(*) = 0      THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE operation = 'Unknown'
UNION ALL SELECT 'cat: Interest Credited',  183114, COUNT(*), CASE WHEN COUNT(*) = 183114 THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE category = 'Interest Credited'
UNION ALL SELECT 'cat: Sanction Interest',  1577,   COUNT(*), CASE WHEN COUNT(*) = 1577   THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE category = 'Sanction Interest'
UNION ALL SELECT 'cat: Statement Fee',      155832, COUNT(*), CASE WHEN COUNT(*) = 155832 THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE category = 'Statement Fee'
UNION ALL SELECT 'cat: Household Payment',  118065, COUNT(*), CASE WHEN COUNT(*) = 118065 THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE category = 'Household Payment'
UNION ALL SELECT 'cat: Old-Age Pension',    30338,  COUNT(*), CASE WHEN COUNT(*) = 30338  THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE category = 'Old-Age Pension'
UNION ALL SELECT 'cat: Insurance Payment',  18500,  COUNT(*), CASE WHEN COUNT(*) = 18500  THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE category = 'Insurance Payment'
UNION ALL SELECT 'cat: Loan Payment',       13580,  COUNT(*), CASE WHEN COUNT(*) = 13580  THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE category = 'Loan Payment'
UNION ALL SELECT 'cat: n/a',                535314, COUNT(*), CASE WHEN COUNT(*) = 535314 THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE category = 'n/a'
UNION ALL SELECT 'cat: Unknown',            0,      COUNT(*), CASE WHEN COUNT(*) = 0      THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE category = 'Unknown'
UNION ALL SELECT 'counterparty_bank is NULL',    782812, COUNT(*), CASE WHEN COUNT(*) = 782812 THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE counterparty_bank IS NULL
UNION ALL SELECT 'counterparty_account is NULL', 782812, COUNT(*), CASE WHEN COUNT(*) = 782812 THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE counterparty_account IS NULL
UNION ALL SELECT 'signed_amount is NULL', 0, COUNT(*), CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'FAIL' END FROM silver.core_trans WHERE signed_amount IS NULL
UNION ALL SELECT 'trans without account (orphan)', 0, COUNT(*), CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'FAIL' END
FROM silver.core_trans t LEFT JOIN silver.core_account a ON a.account_id = t.account_id WHERE a.account_id IS NULL;


