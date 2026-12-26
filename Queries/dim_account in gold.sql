USE BerkaDWH;
GO

CREATE TABLE gold.dim_account
(
    account_key INT IDENTITY(1,1) PRIMARY KEY,
    account_id INT NOT NULL UNIQUE,
    district_key INT,
    frequency NVARCHAR(50),
    account_open_date DATE,

    CONSTRAINT FK_dim_account_district
    FOREIGN KEY (district_key)
    REFERENCES gold.dim_district(district_key)
);
GO


INSERT INTO gold.dim_account
(
    account_id,
    district_key,
    frequency,
    account_open_date
)
SELECT
    a.account_id,
    d.district_key,
    a.frequency,
    a.account_open_date
FROM silver.core_account a
LEFT JOIN gold.dim_district d
    ON a.district_id = d.district_id;