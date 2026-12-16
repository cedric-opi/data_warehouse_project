USE DataWarehouse;


GO
-- SELECT * FROM silver.erp_cust_az12;
-- SELECT DISTINCT gen FROM bronze.erp_cust_az12;
INSERT INTO silver.erp_cust_az12 (
    cid,
    bdate,
    gen
)
SELECT CASE -- Remove NAS prefix
       WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid) - 3) ELSE cid END AS cid,
       CASE -- Remove future dates
       WHEN bdate > GETDATE() THEN NULL ELSE bdate END AS bdate,
       CASE -- Normalize gender
       WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female' WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male' ELSE 'n/a' END AS gen
FROM   bronze.erp_cust_az12;