-- Identify blanks, nulls, duplicates and normalize data, extract key and id
-- Insert cleaned data to silver table
USE DataWarehouse;


GO
SELECT *
FROM   silver.crm_prd_info;

INSERT INTO silver.crm_prd_info (
    prd_id,
    cat_id,
    prd_key,
    prd_nm,
    prd_cost,
    prd_line,
    prd_start_dt,
    prd_end_dt
)
SELECT prd_id,
       REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id, -- derived columns and category id extract
       SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key, -- derived columns and product key extract
       prd_nm,
       ISNULL(prd_cost, 0) AS prd_cost, -- replace NULL values = 0 
       CASE WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain' WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road' WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'Other Sales' WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring' ELSE 'N/A' END AS prd_line, -- normalize data
       CAST (prd_start_dt AS DATE) AS prd_start_dt, -- modify data type from timestamp to date
       CAST (LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt) - 1 AS DATE) AS prd_end_dt -- calculate end date = next start date - 1 day, NULL if it's the last record
FROM   bronze.crm_prd_info;