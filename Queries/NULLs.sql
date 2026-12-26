SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN operation IS NULL THEN 1 ELSE 0 END) AS null_operation,
    SUM(CASE WHEN k_symbol IS NULL THEN 1 ELSE 0 END) AS null_k_symbol,
    SUM(CASE WHEN bank IS NULL THEN 1 ELSE 0 END) AS null_bank,
    SUM(CASE WHEN account IS NULL THEN 1 ELSE 0 END) AS null_account
FROM bronze.core_trans;