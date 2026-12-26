CREATE TABLE gold.dim_card
(
    card_key INT IDENTITY(1,1) PRIMARY KEY,
    card_id INT,
    disp_id INT,
    card_type NVARCHAR(50),
    issued_date DATE,
    dwh_create_date DATETIME2
);


INSERT INTO gold.dim_card
(
    card_id,
    disp_id,
    card_type,
    issued_date,
    dwh_create_date
)
SELECT
    card_id,
    disp_id,
    UPPER(LTRIM(RTRIM(card_type))),
    issued_date,
    GETDATE()
FROM silver.cust_card
WHERE card_id IS NOT NULL;



