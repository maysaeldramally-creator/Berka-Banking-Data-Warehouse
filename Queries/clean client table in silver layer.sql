TRUNCATE TABLE silver.cust_client;

INSERT INTO silver.cust_client
(
    client_id,
    birth_date,
    gender,
    district_id,
    dwh_create_date
)
SELECT
    TRY_CONVERT(INT, client_id),

    TRY_CONVERT(DATE,
        CONCAT(
            '19',
            LEFT(birth_number, 2),
            '-',
            RIGHT('0' + CAST(
                CASE
                    WHEN CAST(SUBSTRING(birth_number, 3, 2) AS INT) > 50
                    THEN CAST(SUBSTRING(birth_number, 3, 2) AS INT) - 50
                    ELSE CAST(SUBSTRING(birth_number, 3, 2) AS INT)
                END AS VARCHAR(2)), 2),
            '-',
            SUBSTRING(birth_number, 5, 2)
        ), 23),

    CASE
        WHEN CAST(SUBSTRING(birth_number, 3, 2) AS INT) > 50
        THEN 'FEMALE'
        ELSE 'MALE'
    END,

    TRY_CONVERT(INT, district_id),

    GETDATE()

FROM bronze.cust_client

WHERE
    TRY_CONVERT(INT, client_id) IS NOT NULL
    AND TRY_CONVERT(INT, district_id) IS NOT NULL
    AND TRY_CONVERT(DATE,
        CONCAT(
            '19',
            LEFT(birth_number, 2),
            '-',
            RIGHT('0' + CAST(
                CASE
                    WHEN CAST(SUBSTRING(birth_number, 3, 2) AS INT) > 50
                    THEN CAST(SUBSTRING(birth_number, 3, 2) AS INT) - 50
                    ELSE CAST(SUBSTRING(birth_number, 3, 2) AS INT)
                END AS VARCHAR(2)), 2),
            '-',
            SUBSTRING(birth_number, 5, 2)
        ), 23) IS NOT NULL;




