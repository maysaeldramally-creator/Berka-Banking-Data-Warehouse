SELECT 'core_account' AS table_name, 4500 AS expected, COUNT(*) AS actual,
       CASE WHEN COUNT(*) = 4500 THEN 'OK' ELSE 'FAIL' END AS result
FROM bronze.core_account
UNION ALL SELECT 'core_trans',    1056320, COUNT(*), CASE WHEN COUNT(*) = 1056320 THEN 'OK' ELSE 'FAIL' END FROM bronze.core_trans
UNION ALL SELECT 'core_loan',     682,     COUNT(*), CASE WHEN COUNT(*) = 682     THEN 'OK' ELSE 'FAIL' END FROM bronze.core_loan
UNION ALL SELECT 'core_order',    6471,    COUNT(*), CASE WHEN COUNT(*) = 6471    THEN 'OK' ELSE 'FAIL' END FROM bronze.core_order
UNION ALL SELECT 'cust_client',   5369,    COUNT(*), CASE WHEN COUNT(*) = 5369    THEN 'OK' ELSE 'FAIL' END FROM bronze.cust_client
UNION ALL SELECT 'cust_disp',     5369,    COUNT(*), CASE WHEN COUNT(*) = 5369    THEN 'OK' ELSE 'FAIL' END FROM bronze.cust_disp
UNION ALL SELECT 'cust_card',     892,     COUNT(*), CASE WHEN COUNT(*) = 892     THEN 'OK' ELSE 'FAIL' END FROM bronze.cust_card
UNION ALL SELECT 'cust_district', 77,      COUNT(*), CASE WHEN COUNT(*) = 77 THEN 'OK' ELSE 'FAIL' END FROM bronze.cust_district;


