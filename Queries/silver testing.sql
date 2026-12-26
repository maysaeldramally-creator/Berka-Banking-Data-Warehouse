/*
=========================================================
Script   : quality_checks_silver.sql
Purpose  : Validates the Silver layer after EXEC silver.load_silver.
Usage    : Run after every load. Every row must be 'OK'.
Sections : 1. Row counts            5. Standardized values
           2. Primary keys          6. Missing values (NULL handling)
           3. Date ranges           7. Business rules & control totals
           4. Text hygiene          8. Referential integrity
Note     : Money totals are compared in cents (amount * 100) to stay exact.
=========================================================
*/
USE BerkaDWH;
GO

IF OBJECT_ID('tempdb..#r') IS NOT NULL DROP TABLE #r;
CREATE TABLE #r (
    id       INT IDENTITY(1,1),
    section  NVARCHAR(40),
    test     NVARCHAR(120),
    expected BIGINT,
    actual   BIGINT,
    result   AS (CASE WHEN expected = actual THEN 'OK' ELSE 'FAIL' END)
);

---------------------------------------------------------
-- 1. ROW COUNTS (Silver must match the source files)
---------------------------------------------------------
INSERT INTO #r (section, test, expected, actual) SELECT '1. Row counts', 'core_account',  4500,    COUNT(*) FROM silver.core_account;
INSERT INTO #r (section, test, expected, actual) SELECT '1. Row counts', 'core_trans',    1056320, COUNT(*) FROM silver.core_trans;
INSERT INTO #r (section, test, expected, actual) SELECT '1. Row counts', 'core_loan',     682,     COUNT(*) FROM silver.core_loan;
INSERT INTO #r (section, test, expected, actual) SELECT '1. Row counts', 'core_order',    6471,    COUNT(*) FROM silver.core_order;
INSERT INTO #r (section, test, expected, actual) SELECT '1. Row counts', 'cust_client',   5369,    COUNT(*) FROM silver.cust_client;
INSERT INTO #r (section, test, expected, actual) SELECT '1. Row counts', 'cust_disp',     5369,    COUNT(*) FROM silver.cust_disp;
INSERT INTO #r (section, test, expected, actual) SELECT '1. Row counts', 'cust_card',     892,     COUNT(*) FROM silver.cust_card;
INSERT INTO #r (section, test, expected, actual) SELECT '1. Row counts', 'cust_district', 77,      COUNT(*) FROM silver.cust_district;

---------------------------------------------------------
-- 2. PRIMARY KEYS (no duplicates, no NULLs). Expectation: 0
---------------------------------------------------------
INSERT INTO #r (section, test, expected, actual) SELECT '2. Primary keys', 'core_account: duplicate/NULL account_id', 0, COUNT(*) FROM (SELECT account_id  FROM silver.core_account  GROUP BY account_id  HAVING COUNT(*) > 1 OR account_id  IS NULL) x;
INSERT INTO #r (section, test, expected, actual) SELECT '2. Primary keys', 'core_trans: duplicate/NULL trans_id',     0, COUNT(*) FROM (SELECT trans_id    FROM silver.core_trans    GROUP BY trans_id    HAVING COUNT(*) > 1 OR trans_id    IS NULL) x;
INSERT INTO #r (section, test, expected, actual) SELECT '2. Primary keys', 'core_loan: duplicate/NULL loan_id',       0, COUNT(*) FROM (SELECT loan_id     FROM silver.core_loan     GROUP BY loan_id     HAVING COUNT(*) > 1 OR loan_id     IS NULL) x;
INSERT INTO #r (section, test, expected, actual) SELECT '2. Primary keys', 'core_order: duplicate/NULL order_id',     0, COUNT(*) FROM (SELECT order_id    FROM silver.core_order    GROUP BY order_id    HAVING COUNT(*) > 1 OR order_id    IS NULL) x;
INSERT INTO #r (section, test, expected, actual) SELECT '2. Primary keys', 'cust_client: duplicate/NULL client_id',   0, COUNT(*) FROM (SELECT client_id   FROM silver.cust_client   GROUP BY client_id   HAVING COUNT(*) > 1 OR client_id   IS NULL) x;
INSERT INTO #r (section, test, expected, actual) SELECT '2. Primary keys', 'cust_disp: duplicate/NULL disp_id',       0, COUNT(*) FROM (SELECT disp_id     FROM silver.cust_disp     GROUP BY disp_id     HAVING COUNT(*) > 1 OR disp_id     IS NULL) x;
INSERT INTO #r (section, test, expected, actual) SELECT '2. Primary keys', 'cust_card: duplicate/NULL card_id',       0, COUNT(*) FROM (SELECT card_id     FROM silver.cust_card     GROUP BY card_id     HAVING COUNT(*) > 1 OR card_id     IS NULL) x;
INSERT INTO #r (section, test, expected, actual) SELECT '2. Primary keys', 'cust_district: duplicate/NULL district_id',0, COUNT(*) FROM (SELECT district_id FROM silver.cust_district GROUP BY district_id HAVING COUNT(*) > 1 OR district_id IS NULL) x;

---------------------------------------------------------
-- 3. DATE RANGES (rows that are NULL or outside the source range). Expectation: 0
---------------------------------------------------------
INSERT INTO #r (section, test, expected, actual) SELECT '3. Date ranges', 'core_account.account_open_date', 0, COUNT(*) FROM silver.core_account WHERE account_open_date IS NULL OR account_open_date NOT BETWEEN '1993-01-01' AND '1997-12-29';
INSERT INTO #r (section, test, expected, actual) SELECT '3. Date ranges', 'core_trans.trans_date',         0, COUNT(*) FROM silver.core_trans   WHERE trans_date IS NULL        OR trans_date        NOT BETWEEN '1993-01-01' AND '1998-12-31';
INSERT INTO #r (section, test, expected, actual) SELECT '3. Date ranges', 'core_loan.loan_date',           0, COUNT(*) FROM silver.core_loan    WHERE loan_date IS NULL         OR loan_date         NOT BETWEEN '1993-07-05' AND '1998-12-08';
INSERT INTO #r (section, test, expected, actual) SELECT '3. Date ranges', 'cust_card.issued_date',         0, COUNT(*) FROM silver.cust_card    WHERE issued_date IS NULL       OR issued_date       NOT BETWEEN '1993-11-07' AND '1998-12-29';
INSERT INTO #r (section, test, expected, actual) SELECT '3. Date ranges', 'cust_client.birth_date (1911-1987)', 0, COUNT(*) FROM silver.cust_client WHERE birth_date IS NULL OR YEAR(birth_date) NOT BETWEEN 1911 AND 1987;

---------------------------------------------------------
-- 4. TEXT HYGIENE (leading/trailing spaces). Expectation: 0
-- DATALENGTH is used because '=' ignores trailing spaces.
---------------------------------------------------------
INSERT INTO #r (section, test, expected, actual) SELECT '4. Text hygiene', 'core_account.frequency',        0, COUNT(*) FROM silver.core_account  WHERE DATALENGTH(frequency)        <> DATALENGTH(TRIM(frequency));
INSERT INTO #r (section, test, expected, actual) SELECT '4. Text hygiene', 'core_trans.operation',          0, COUNT(*) FROM silver.core_trans    WHERE DATALENGTH(operation)        <> DATALENGTH(TRIM(operation));
INSERT INTO #r (section, test, expected, actual) SELECT '4. Text hygiene', 'core_trans.category',           0, COUNT(*) FROM silver.core_trans    WHERE DATALENGTH(category)         <> DATALENGTH(TRIM(category));
INSERT INTO #r (section, test, expected, actual) SELECT '4. Text hygiene', 'core_trans.counterparty_bank',  0, COUNT(*) FROM silver.core_trans    WHERE DATALENGTH(counterparty_bank) <> DATALENGTH(TRIM(counterparty_bank));
INSERT INTO #r (section, test, expected, actual) SELECT '4. Text hygiene', 'core_loan.status_desc',         0, COUNT(*) FROM silver.core_loan     WHERE DATALENGTH(status_desc)      <> DATALENGTH(TRIM(status_desc));
INSERT INTO #r (section, test, expected, actual) SELECT '4. Text hygiene', 'core_order.category',           0, COUNT(*) FROM silver.core_order    WHERE DATALENGTH(category)         <> DATALENGTH(TRIM(category));
INSERT INTO #r (section, test, expected, actual) SELECT '4. Text hygiene', 'core_order.bank_to',            0, COUNT(*) FROM silver.core_order    WHERE DATALENGTH(bank_to)          <> DATALENGTH(TRIM(bank_to));
INSERT INTO #r (section, test, expected, actual) SELECT '4. Text hygiene', 'cust_client.gender',            0, COUNT(*) FROM silver.cust_client   WHERE DATALENGTH(gender)           <> DATALENGTH(TRIM(gender));
INSERT INTO #r (section, test, expected, actual) SELECT '4. Text hygiene', 'cust_disp.disp_role',           0, COUNT(*) FROM silver.cust_disp     WHERE DATALENGTH(disp_role)        <> DATALENGTH(TRIM(disp_role));
INSERT INTO #r (section, test, expected, actual) SELECT '4. Text hygiene', 'cust_card.card_type',           0, COUNT(*) FROM silver.cust_card     WHERE DATALENGTH(card_type)        <> DATALENGTH(TRIM(card_type));
INSERT INTO #r (section, test, expected, actual) SELECT '4. Text hygiene', 'cust_district.district_name',   0, COUNT(*) FROM silver.cust_district WHERE DATALENGTH(district_name)    <> DATALENGTH(TRIM(district_name));
INSERT INTO #r (section, test, expected, actual) SELECT '4. Text hygiene', 'cust_district.region',          0, COUNT(*) FROM silver.cust_district WHERE DATALENGTH(region)           <> DATALENGTH(TRIM(region));

---------------------------------------------------------
-- 5. STANDARDIZED VALUES (translated values + nothing unmapped)
---------------------------------------------------------
-- core_account.frequency
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'account.frequency = Monthly',           4167, COUNT(*) FROM silver.core_account WHERE frequency = 'Monthly';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'account.frequency = Weekly',            240,  COUNT(*) FROM silver.core_account WHERE frequency = 'Weekly';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'account.frequency = After Transaction', 93,   COUNT(*) FROM silver.core_account WHERE frequency = 'After Transaction';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'account.frequency unmapped (n/a)',      0,    COUNT(*) FROM silver.core_account WHERE frequency = 'n/a';

-- core_trans.direction
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.direction = Credit',  405083, COUNT(*) FROM silver.core_trans WHERE direction = 'Credit';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.direction = Debit',   651237, COUNT(*) FROM silver.core_trans WHERE direction = 'Debit';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.direction = Unknown', 0,      COUNT(*) FROM silver.core_trans WHERE direction = 'Unknown';

-- core_trans.operation
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.operation = Cash Deposit',      156743, COUNT(*) FROM silver.core_trans WHERE operation = 'Cash Deposit';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.operation = Incoming Transfer', 65226,  COUNT(*) FROM silver.core_trans WHERE operation = 'Incoming Transfer';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.operation = Cash Withdrawal',   434918, COUNT(*) FROM silver.core_trans WHERE operation = 'Cash Withdrawal';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.operation = Outgoing Transfer', 208283, COUNT(*) FROM silver.core_trans WHERE operation = 'Outgoing Transfer';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.operation = Card Withdrawal',   8036,   COUNT(*) FROM silver.core_trans WHERE operation = 'Card Withdrawal';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.operation = n/a',               183114, COUNT(*) FROM silver.core_trans WHERE operation = 'n/a';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.operation = Unknown',           0,      COUNT(*) FROM silver.core_trans WHERE operation = 'Unknown';

-- core_trans.category
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.category = Interest Credited', 183114, COUNT(*) FROM silver.core_trans WHERE category = 'Interest Credited';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.category = Sanction Interest', 1577,   COUNT(*) FROM silver.core_trans WHERE category = 'Sanction Interest';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.category = Statement Fee',     155832, COUNT(*) FROM silver.core_trans WHERE category = 'Statement Fee';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.category = Household Payment', 118065, COUNT(*) FROM silver.core_trans WHERE category = 'Household Payment';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.category = Old-Age Pension',   30338,  COUNT(*) FROM silver.core_trans WHERE category = 'Old-Age Pension';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.category = Insurance Payment', 18500,  COUNT(*) FROM silver.core_trans WHERE category = 'Insurance Payment';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.category = Loan Payment',      13580,  COUNT(*) FROM silver.core_trans WHERE category = 'Loan Payment';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.category = n/a',               535314, COUNT(*) FROM silver.core_trans WHERE category = 'n/a';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'trans.category = Unknown',           0,      COUNT(*) FROM silver.core_trans WHERE category = 'Unknown';

-- core_loan.status
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'loan.status = A',                203, COUNT(*) FROM silver.core_loan WHERE status = 'A';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'loan.status = B',                31,  COUNT(*) FROM silver.core_loan WHERE status = 'B';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'loan.status = C',                403, COUNT(*) FROM silver.core_loan WHERE status = 'C';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'loan.status = D',                45,  COUNT(*) FROM silver.core_loan WHERE status = 'D';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'loan.status_desc unmapped (n/a)', 0,  COUNT(*) FROM silver.core_loan WHERE status_desc = 'n/a';

-- core_order.category
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'order.category = Household Payment', 3502, COUNT(*) FROM silver.core_order WHERE category = 'Household Payment';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'order.category = n/a',               1379, COUNT(*) FROM silver.core_order WHERE category = 'n/a';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'order.category = Loan Payment',      717,  COUNT(*) FROM silver.core_order WHERE category = 'Loan Payment';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'order.category = Insurance Payment', 532,  COUNT(*) FROM silver.core_order WHERE category = 'Insurance Payment';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'order.category = Leasing',           341,  COUNT(*) FROM silver.core_order WHERE category = 'Leasing';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'order.category IS NULL',             0,    COUNT(*) FROM silver.core_order WHERE category IS NULL;
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'order.category = Unknown',           0,    COUNT(*) FROM silver.core_order WHERE category = 'Unknown';

-- cust_client.gender
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'client.gender = Female',        2645, COUNT(*) FROM silver.cust_client WHERE gender = 'Female';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'client.gender = Male',          2724, COUNT(*) FROM silver.cust_client WHERE gender = 'Male';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'client.gender other or NULL',   0,    COUNT(*) FROM silver.cust_client WHERE gender NOT IN ('Female','Male') OR gender IS NULL;

-- cust_disp.disp_role
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'disp.disp_role = Owner',     4500, COUNT(*) FROM silver.cust_disp WHERE disp_role = 'Owner';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'disp.disp_role = Disponent', 869,  COUNT(*) FROM silver.cust_disp WHERE disp_role = 'Disponent';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'disp.disp_role unmapped (n/a)', 0, COUNT(*) FROM silver.cust_disp WHERE disp_role = 'n/a';

-- cust_card.card_type
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'card.card_type = Classic',  659, COUNT(*) FROM silver.cust_card WHERE card_type = 'Classic';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'card.card_type = Junior',   145, COUNT(*) FROM silver.cust_card WHERE card_type = 'Junior';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'card.card_type = Gold',     88,  COUNT(*) FROM silver.cust_card WHERE card_type = 'Gold';
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'card.card_type unmapped (n/a)', 0, COUNT(*) FROM silver.cust_card WHERE card_type = 'n/a';

-- cust_district.region
INSERT INTO #r (section, test, expected, actual) SELECT '5. Values', 'district: distinct regions', 8, COUNT(DISTINCT region) FROM silver.cust_district;

---------------------------------------------------------
-- 6. MISSING VALUES (NULL handling)
---------------------------------------------------------
INSERT INTO #r (section, test, expected, actual) SELECT '6. NULL handling', 'trans.counterparty_bank IS NULL',    782812, COUNT(*) FROM silver.core_trans WHERE counterparty_bank IS NULL;
INSERT INTO #r (section, test, expected, actual) SELECT '6. NULL handling', 'trans.counterparty_account IS NULL', 782812, COUNT(*) FROM silver.core_trans WHERE counterparty_account IS NULL;
INSERT INTO #r (section, test, expected, actual) SELECT '6. NULL handling', 'trans.signed_amount IS NULL',        0,      COUNT(*) FROM silver.core_trans WHERE signed_amount IS NULL;
INSERT INTO #r (section, test, expected, actual) SELECT '6. NULL handling', 'district.unemployment_rate_95 IS NULL (the "?")', 1, COUNT(*) FROM silver.cust_district WHERE unemployment_rate_95 IS NULL;
INSERT INTO #r (section, test, expected, actual) SELECT '6. NULL handling', 'district.crimes_95 IS NULL (the "?")',             1, COUNT(*) FROM silver.cust_district WHERE crimes_95 IS NULL;
INSERT INTO #r (section, test, expected, actual) SELECT '6. NULL handling', 'district.unemployment_rate_96 IS NULL',             0, COUNT(*) FROM silver.cust_district WHERE unemployment_rate_96 IS NULL;
INSERT INTO #r (section, test, expected, actual) SELECT '6. NULL handling', 'district.crimes_96 IS NULL',                       0, COUNT(*) FROM silver.cust_district WHERE crimes_96 IS NULL;

---------------------------------------------------------
-- 7. BUSINESS RULES & CONTROL TOTALS (money in cents)
---------------------------------------------------------
INSERT INTO #r (section, test, expected, actual) SELECT '7. Business rules', 'loan: amount <> duration x monthly_payment', 0,  COUNT(*) FROM silver.core_loan WHERE amount <> duration_months * monthly_payment;
INSERT INTO #r (section, test, expected, actual) SELECT '7. Business rules', 'loan: defaulted loans (status B or D)',      76, COUNT(*) FROM silver.core_loan WHERE status IN ('B','D');
INSERT INTO #r (section, test, expected, actual) SELECT '7. Business rules', 'loan: total amount (cents) = 103,261,740.00', 10326174000,  CAST(SUM(amount) * 100 AS BIGINT) FROM silver.core_loan;
INSERT INTO #r (section, test, expected, actual) SELECT '7. Business rules', 'trans: total Credit (cents) = 3,227,472,424.50', 322747242450, CAST(SUM(amount) * 100 AS BIGINT) FROM silver.core_trans WHERE direction = 'Credit';
INSERT INTO #r (section, test, expected, actual) SELECT '7. Business rules', 'trans: total Debit (cents) = 3,030,321,135.80',  303032113580, CAST(SUM(amount) * 100 AS BIGINT) FROM silver.core_trans WHERE direction = 'Debit';
INSERT INTO #r (section, test, expected, actual) SELECT '7. Business rules', 'trans: net signed_amount (cents) = 197,151,288.70', 19715128870, CAST(SUM(signed_amount) * 100 AS BIGINT) FROM silver.core_trans;
INSERT INTO #r (section, test, expected, actual) SELECT '7. Business rules', 'trans: overdrawn rows (balance < 0)', 2999, COUNT(*) FROM silver.core_trans WHERE balance < 0;
INSERT INTO #r (section, test, expected, actual) SELECT '7. Business rules', 'trans: zero-amount rows',              14,   COUNT(*) FROM silver.core_trans WHERE amount = 0;
INSERT INTO #r (section, test, expected, actual) SELECT '7. Business rules', 'order: total amount (cents) = 21,228,993.60', 2122899360, CAST(SUM(amount) * 100 AS BIGINT) FROM silver.core_order;

---------------------------------------------------------
-- 8. REFERENTIAL INTEGRITY (orphans). Expectation: 0
---------------------------------------------------------
INSERT INTO #r (section, test, expected, actual) SELECT '8. Relationships', 'disp -> client',      0, COUNT(*) FROM silver.cust_disp d    LEFT JOIN silver.cust_client   c ON c.client_id   = d.client_id   WHERE c.client_id   IS NULL;
INSERT INTO #r (section, test, expected, actual) SELECT '8. Relationships', 'disp -> account',     0, COUNT(*) FROM silver.cust_disp d    LEFT JOIN silver.core_account  a ON a.account_id  = d.account_id  WHERE a.account_id  IS NULL;
INSERT INTO #r (section, test, expected, actual) SELECT '8. Relationships', 'card -> disp',        0, COUNT(*) FROM silver.cust_card k    LEFT JOIN silver.cust_disp     d ON d.disp_id     = k.disp_id     WHERE d.disp_id     IS NULL;
INSERT INTO #r (section, test, expected, actual) SELECT '8. Relationships', 'client -> district',  0, COUNT(*) FROM silver.cust_client c  LEFT JOIN silver.cust_district x ON x.district_id = c.district_id WHERE x.district_id IS NULL;
INSERT INTO #r (section, test, expected, actual) SELECT '8. Relationships', 'account -> district', 0, COUNT(*) FROM silver.core_account a LEFT JOIN silver.cust_district x ON x.district_id = a.district_id WHERE x.district_id IS NULL;
INSERT INTO #r (section, test, expected, actual) SELECT '8. Relationships', 'loan -> account',     0, COUNT(*) FROM silver.core_loan l    LEFT JOIN silver.core_account  a ON a.account_id  = l.account_id  WHERE a.account_id  IS NULL;
INSERT INTO #r (section, test, expected, actual) SELECT '8. Relationships', 'order -> account',    0, COUNT(*) FROM silver.core_order o   LEFT JOIN silver.core_account  a ON a.account_id  = o.account_id  WHERE a.account_id  IS NULL;
INSERT INTO #r (section, test, expected, actual) SELECT '8. Relationships', 'trans -> account',    0, COUNT(*) FROM silver.core_trans t   LEFT JOIN silver.core_account  a ON a.account_id  = t.account_id  WHERE a.account_id  IS NULL;
INSERT INTO #r (section, test, expected, actual)
SELECT '8. Relationships', 'accounts without exactly 1 Owner', 0, COUNT(*)
FROM (SELECT a.account_id
      FROM silver.core_account a
      LEFT JOIN silver.cust_disp d ON d.account_id = a.account_id AND d.disp_role = 'Owner'
      GROUP BY a.account_id
      HAVING COUNT(d.disp_id) <> 1) x;

---------------------------------------------------------
-- RESULTS
---------------------------------------------------------
-- (1) Summary
SELECT COUNT(*)                                          AS total_tests,
       SUM(CASE WHEN result = 'OK'   THEN 1 ELSE 0 END)  AS passed,
       SUM(CASE WHEN result = 'FAIL' THEN 1 ELSE 0 END)  AS failed
FROM #r;

-- (2) Failed tests only (empty = all good)
SELECT section, test, expected, actual, result FROM #r WHERE result = 'FAIL' ORDER BY id;

-- (3) Full report
SELECT section, test, expected, actual, result FROM #r ORDER BY id;