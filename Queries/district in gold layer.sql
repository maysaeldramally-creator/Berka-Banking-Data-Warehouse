USE BerkaDWH;
GO

CREATE TABLE gold.dim_district
(
    district_key INT IDENTITY(1,1) PRIMARY KEY,
    district_id INT NOT NULL UNIQUE,
    district_name NVARCHAR(100),
    region NVARCHAR(100),
    population INT,
    municipalities_lt_500 INT,
    municipalities_500_1999 INT,
    municipalities_2000_9999 INT,
    municipalities_ge_10000 INT,
    cities_count INT,
    urban_ratio_pct DECIMAL(10,2),
    avg_salary INT,
    unemployment_rate_95 DECIMAL(10,2),
    unemployment_rate_96 DECIMAL(10,2),
    entrepreneurs_per_1000 INT,
    crimes_95 INT,
    crimes_96 INT
);
GO


INSERT INTO gold.dim_district
(
    district_id,
    district_name,
    region,
    population,
    municipalities_lt_500,
    municipalities_500_1999,
    municipalities_2000_9999,
    municipalities_ge_10000,
    cities_count,
    urban_ratio_pct,
    avg_salary,
    unemployment_rate_95,
    unemployment_rate_96,
    entrepreneurs_per_1000,
    crimes_95,
    crimes_96
)
SELECT
    district_id,
    district_name,
    region,
    population,
    municipalities_lt_500,
    municipalities_500_1999,
    municipalities_2000_9999,
    municipalities_ge_10000,
    cities_count,
    urban_ratio_pct,
    avg_salary,
    unemployment_rate_95,
    unemployment_rate_96,
    entrepreneurs_per_1000,
    crimes_95,
    crimes_96
FROM silver.cust_district;


