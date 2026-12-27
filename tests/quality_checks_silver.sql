/*
 Project: PostgreSQL Data Warehouse & Analytics
 Author: Cheick Oumar DOUMBIA
 Script: quality_checks_silver.sql
 Purpose: Read-only checks to inspect Silver data quality.
 Run against the datawarehouse database in pgAdmin 4.
*/
-- Row counts for each Silver table.
SELECT 'crm_cust_info' AS table_name, COUNT(*) AS row_count FROM silver.crm_cust_info
UNION ALL SELECT 'crm_prd_info',COUNT(*) FROM silver.crm_prd_info
UNION ALL SELECT 'crm_sales_details',COUNT(*) FROM silver.crm_sales_details
UNION ALL SELECT 'erp_cust_az12',COUNT(*) FROM silver.erp_cust_az12
UNION ALL SELECT 'erp_loc_a101',COUNT(*) FROM silver.erp_loc_a101
UNION ALL SELECT 'erp_px_cat_g1v2',COUNT(*) FROM silver.erp_px_cat_g1v2;

-- Duplicated customer IDs (expected: no rows).
SELECT cst_id, COUNT(*) FROM silver.crm_cust_info GROUP BY cst_id HAVING COUNT(*) > 1;

-- Product validity windows that do not make sense (expected: no rows).
SELECT * FROM silver.crm_prd_info WHERE prd_end_dt < prd_start_dt;

-- Invalid sales dates or date order (inspect and resolve source anomalies).
SELECT * FROM silver.crm_sales_details
WHERE sls_order_dt IS NULL OR sls_ship_dt IS NULL OR sls_due_dt IS NULL
   OR sls_ship_dt < sls_order_dt OR sls_due_dt < sls_order_dt;

-- Sales values requiring review.
SELECT * FROM silver.crm_sales_details
WHERE sls_quantity IS NULL OR sls_quantity <= 0
   OR sls_price IS NULL OR sls_sales IS NULL
   OR sls_sales <> sls_quantity * sls_price;

-- Missing dimension references in the prepared data.
SELECT s.sls_prd_key, COUNT(*) AS affected_sales
FROM silver.crm_sales_details s
LEFT JOIN silver.crm_prd_info p ON s.sls_prd_key=p.prd_key
WHERE p.prd_key IS NULL GROUP BY s.sls_prd_key;
