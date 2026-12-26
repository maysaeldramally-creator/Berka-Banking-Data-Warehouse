truncate table silver.cust_district;
INSERT INTO silver.cust_district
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
    crimes_96,
    dwh_create_date
)
SELECT
    A1,
    LTRIM(RTRIM(A2)),
    LTRIM(RTRIM(A3)),
    A4,
    A5,
    A6,
    A7,
    A8,
    A9,
    A10,
    A11,
    TRY_CONVERT(DECIMAL(10,2), NULLIF(LTRIM(RTRIM(A12)), '?')),
    TRY_CONVERT(DECIMAL(10,2), NULLIF(LTRIM(RTRIM(A13)), '?')),
    A14,
   TRY_CONVERT(INT, NULLIF(LTRIM(RTRIM(CAST(A15 AS NVARCHAR(50)))), '?')),
    A16,
    GETDATE()

FROM bronze.cust_district

WHERE
    A1 IS NOT NULL
    AND NULLIF(LTRIM(RTRIM(A2)), '') IS NOT NULL;


select * from silver.core_order