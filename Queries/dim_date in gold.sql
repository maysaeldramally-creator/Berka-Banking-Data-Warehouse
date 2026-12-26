USE BerkaDWH;
GO

CREATE TABLE gold.dim_date
(
    date_key INT PRIMARY KEY,
    full_date DATE NOT NULL UNIQUE,
    day_number INT,
    day_name NVARCHAR(20),
    month_number INT,
    month_name NVARCHAR(20),
    quarter_number INT,
    year_number INT,
    is_weekend BIT
);
GO

DECLARE @StartDate DATE;
DECLARE @EndDate DATE;

SELECT
    @StartDate = MIN(trans_date),
    @EndDate = MAX(trans_date)
FROM silver.core_trans;

;WITH DateSeries AS
(
    SELECT @StartDate AS FullDate

    UNION ALL

    SELECT DATEADD(DAY, 1, FullDate)
    FROM DateSeries
    WHERE FullDate < @EndDate
)

INSERT INTO gold.dim_date
(
    date_key,
    full_date,
    day_number,
    day_name,
    month_number,
    month_name,
    quarter_number,
    year_number,
    is_weekend
)
SELECT
    CONVERT(INT, FORMAT(FullDate, 'yyyyMMdd')),
    FullDate,
    DAY(FullDate),
    DATENAME(WEEKDAY, FullDate),
    MONTH(FullDate),
    DATENAME(MONTH, FullDate),
    DATEPART(QUARTER, FullDate),
    YEAR(FullDate),
    CASE
        WHEN DATENAME(WEEKDAY, FullDate) IN ('Saturday', 'Sunday')
        THEN 1
        ELSE 0
    END
FROM DateSeries
OPTION (MAXRECURSION 0);



SELECT *
FROM gold.dim_date
ORDER BY full_date;

SELECT
    COUNT(*) AS total_dates,
    MIN(full_date) AS first_date,
    MAX(full_date) AS last_date
FROM gold.dim_date;