USE BerkaDWH;
GO

CREATE TABLE gold.dim_customer
(
    customer_key INT IDENTITY(1,1) PRIMARY KEY,
    client_id INT NOT NULL UNIQUE,
    birth_date DATE,
    gender NVARCHAR(10),
    district_key INT,

    CONSTRAINT FK_dim_customer_district
    FOREIGN KEY (district_key)
    REFERENCES gold.dim_district(district_key)
);
GO

INSERT INTO gold.dim_customer
(
    client_id,
    birth_date,
    gender,
    district_key
)
SELECT
    c.client_id,
    c.birth_date,
    c.gender,
    d.district_key
FROM silver.cust_client c
LEFT JOIN gold.dim_district d
    ON c.district_id = d.district_id;