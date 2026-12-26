TRUNCATE TABLE bronze.core_account;
BULK INSERT bronze.core_account
FROM 'C:\Users\Mysa\Desktop\Banking Project\account.csv'
WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIELDTERMINATOR = ';', FIRSTROW = 2, TABLOCK);

TRUNCATE TABLE bronze.core_trans;
BULK INSERT bronze.core_trans
FROM 'C:\Users\Mysa\Desktop\Banking Project\trans.csv'
WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIELDTERMINATOR = ';', FIRSTROW = 2, TABLOCK);

TRUNCATE TABLE bronze.cust_district;
BULK INSERT bronze.cust_district
FROM 'C:\Users\Mysa\Desktop\Banking Project\district.csv'
WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIELDTERMINATOR = ';', FIRSTROW = 2, TABLOCK);
TRUNCATE TABLE bronze.core_loan;
BULK INSERT bronze.core_loan
FROM 'C:\Users\Mysa\Desktop\Banking Project\loan.csv'
WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIELDTERMINATOR = ';', FIRSTROW = 2, TABLOCK);

TRUNCATE TABLE bronze.core_order;
BULK INSERT bronze.core_order
FROM 'C:\Users\Mysa\Desktop\Banking Project\order.csv'
WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIELDTERMINATOR = ';', FIRSTROW = 2, TABLOCK);

TRUNCATE TABLE bronze.cust_client;
BULK INSERT bronze.cust_client
FROM 'C:\Users\Mysa\Desktop\Banking Project\client.csv'
WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIELDTERMINATOR = ';', FIRSTROW = 2, TABLOCK);

TRUNCATE TABLE bronze.cust_disp;
BULK INSERT bronze.cust_disp
FROM 'C:\Users\Mysa\Desktop\Banking Project\disp.csv'
WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIELDTERMINATOR = ';', FIRSTROW = 2, TABLOCK);

TRUNCATE TABLE bronze.cust_card;
BULK INSERT bronze.cust_card
FROM 'C:\Users\Mysa\Desktop\Banking Project\card.csv'
WITH (FORMAT = 'CSV', FIELDQUOTE = '"', FIELDTERMINATOR = ';', FIRSTROW = 2, TABLOCK);



SELECT 'core_account' t, COUNT(*) n FROM bronze.core_account UNION ALL
SELECT 'core_trans',   COUNT(*) FROM bronze.core_trans;