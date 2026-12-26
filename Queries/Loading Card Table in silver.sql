INSERT INTO silver.cust_card
(
    card_id,
    disp_id,
    card_type,
    issued_date,
    dwh_create_date
)
SELECT
    TRY_CONVERT(INT, card_id),
    TRY_CONVERT(INT, disp_id),
    LOWER(LTRIM(RTRIM(type))),
    TRY_CONVERT(DATE, LEFT(issued, 6), 12),
    GETDATE()
FROM bronze.cust_card
WHERE
    TRY_CONVERT(INT, card_id) IS NOT NULL
    AND TRY_CONVERT(INT, disp_id) IS NOT NULL
    AND LOWER(LTRIM(RTRIM(type))) IN ('classic', 'junior', 'gold')
    AND TRY_CONVERT(DATE, LEFT(issued, 6), 12) IS NOT NULL;

    select *from silver.cust_card