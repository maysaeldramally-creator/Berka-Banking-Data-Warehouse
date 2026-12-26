INSERT INTO silver.cust_disp
(
    disp_id,
    client_id,
    account_id,
    disp_role,
    dwh_create_date
)
SELECT
    TRY_CONVERT(INT, disp_id),
    TRY_CONVERT(INT, client_id),
    TRY_CONVERT(INT, account_id),
    UPPER(LTRIM(RTRIM(type))),
    GETDATE()
FROM bronze.cust_disp
WHERE
    TRY_CONVERT(INT, disp_id) IS NOT NULL
    AND TRY_CONVERT(INT, client_id) IS NOT NULL
    AND TRY_CONVERT(INT, account_id) IS NOT NULL
    AND UPPER(LTRIM(RTRIM(type))) IN ('OWNER', 'DISPONENT');
