-- Identify blanks, nulls, duplicates and normalize data
-- Insert into silver with proper transformations
USE DataWarehouse;


GO
SELECT *
FROM   silver.crm_cust_info;

INSERT INTO silver.crm_cust_info (
    cst_id,
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_gndr,
    cst_marital_status,
    cst_create_date
)
SELECT cst_id,
       cst_key,
       TRIM(cst_firstname) AS cst_firstname,
       TRIM(cst_lastname) AS cst_lastname,
       CASE WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male' WHEN UPPER(TRIM(cst_gndr -- Normalize values to readable format
                                                              )) = 'F' THEN 'Female' ELSE 'N/A' END AS cst_gndr, -- Handle missing values
       CASE WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single' WHEN UPPER(TRIM(cst_marital_status -- Normalize values to readable format
                                                                          )) = 'M' THEN 'Married' ELSE 'N/A' END AS cst_marital_status, -- Handle missing values 
       cst_create_date
FROM   (SELECT *,
               ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date) AS flag_last
        FROM   bronze.crm_cust_info
        WHERE  cst_id IS NOT NULL) AS a -- Remove duplicates
WHERE  flag_last = 1; -- Select the most recent record per customer