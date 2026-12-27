/*
 Project: PostgreSQL Data Warehouse & Analytics
 Author: Cheick Oumar DOUMBIA
 Script: load_silver.sql
 Purpose: Full-refresh Bronze-to-Silver transformation procedure.
 Run against the datawarehouse database in pgAdmin 4.
*/
-- This procedure uses one transaction per CALL. An error rolls back the load.
CREATE OR REPLACE PROCEDURE silver.load_silver()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMPTZ;
    total_duration NUMERIC;
BEGIN
    start_time := clock_timestamp();
    RAISE NOTICE '================================';
    RAISE NOTICE 'Starting Silver Layer Loading';
    RAISE NOTICE '================================';

    -- CRM CUSTOMERS: retain latest record per non-null ID; normalize labels.
    TRUNCATE TABLE silver.crm_cust_info;
    INSERT INTO silver.crm_cust_info
      (cst_id,cst_key,cst_firstname,cst_lastname,cst_marital_status,cst_gndr,cst_create_date)
    SELECT cst_id, NULLIF(TRIM(cst_key),''), NULLIF(TRIM(cst_firstname),''),
           NULLIF(TRIM(cst_lastname),''),
           CASE UPPER(TRIM(cst_marital_status)) WHEN 'S' THEN 'Single' WHEN 'M' THEN 'Married' ELSE 'n/a' END,
           CASE UPPER(TRIM(cst_gndr)) WHEN 'M' THEN 'Male' WHEN 'F' THEN 'Female' ELSE 'n/a' END,
           cst_create_date
    FROM (
       SELECT *, ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC NULLS LAST, ctid DESC) AS rn
       FROM bronze.crm_cust_info
    ) x WHERE rn = 1 AND cst_id IS NOT NULL;

    -- CRM PRODUCTS: split category from key, standardize product line,
    -- and derive end dates from the next version's start date.
    TRUNCATE TABLE silver.crm_prd_info;
    INSERT INTO silver.crm_prd_info
      (prd_id,cat_id,prd_key,prd_nm,prd_cost,prd_line,prd_start_dt,prd_end_dt)
    SELECT prd_id,
           REPLACE(SPLIT_PART(prd_key,'-',1) || '-' || SPLIT_PART(prd_key,'-',2),'-','_'),
           SUBSTRING(prd_key FROM 7), TRIM(prd_nm), COALESCE(prd_cost,0),
           CASE UPPER(TRIM(prd_line)) WHEN 'M' THEN 'Mountain' WHEN 'R' THEN 'Road' WHEN 'S' THEN 'Other Sales' WHEN 'T' THEN 'Touring' ELSE 'n/a' END,
           prd_start_dt,
           (LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt, prd_id) - 1)
    FROM bronze.crm_prd_info;

    -- CRM SALES: validate YYYYMMDD dates before converting them.
    -- to_date() can normalize invalid calendar dates, so round-trip check.
    TRUNCATE TABLE silver.crm_sales_details;
    INSERT INTO silver.crm_sales_details
      (sls_ord_num,sls_prd_key,sls_cust_id,sls_order_dt,sls_ship_dt,sls_due_dt,sls_sales,sls_quantity,sls_price)
    WITH raw_dates AS (
      SELECT *,
        CASE WHEN sls_order_dt BETWEEN 10000101 AND 99991231 THEN sls_order_dt::TEXT END AS order_txt,
        CASE WHEN sls_ship_dt BETWEEN 10000101 AND 99991231 THEN sls_ship_dt::TEXT END AS ship_txt,
        CASE WHEN sls_due_dt BETWEEN 10000101 AND 99991231 THEN sls_due_dt::TEXT END AS due_txt
      FROM bronze.crm_sales_details
    ), parsed AS (
      SELECT *,
        CASE WHEN order_txt ~ '^[0-9]{4}(0[1-9]|1[0-2])(0[1-9]|[12][0-9]|3[01])$' THEN TO_DATE(order_txt,'YYYYMMDD') END AS order_parsed,
        CASE WHEN ship_txt ~ '^[0-9]{4}(0[1-9]|1[0-2])(0[1-9]|[12][0-9]|3[01])$' THEN TO_DATE(ship_txt,'YYYYMMDD') END AS ship_parsed,
        CASE WHEN due_txt ~ '^[0-9]{4}(0[1-9]|1[0-2])(0[1-9]|[12][0-9]|3[01])$' THEN TO_DATE(due_txt,'YYYYMMDD') END AS due_parsed
      FROM raw_dates
    )
    SELECT sls_ord_num,sls_prd_key,sls_cust_id,
      CASE WHEN TO_CHAR(order_parsed,'YYYYMMDD')=order_txt THEN order_parsed END,
      CASE WHEN TO_CHAR(ship_parsed,'YYYYMMDD')=ship_txt THEN ship_parsed END,
      CASE WHEN TO_CHAR(due_parsed,'YYYYMMDD')=due_txt THEN due_parsed END,
      CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales <> sls_quantity * ABS(sls_price)
           THEN sls_quantity * ABS(COALESCE(sls_price,0)) ELSE sls_sales END,
      sls_quantity,
      CASE WHEN sls_price IS NULL OR sls_price <= 0 THEN
           CASE WHEN sls_quantity > 0 THEN ROUND(ABS(sls_sales)::NUMERIC/sls_quantity,2) END
           ELSE ABS(sls_price) END
    FROM parsed;

    -- ERP CUSTOMER: remove the NAS prefix; reject future birth dates.
    TRUNCATE TABLE silver.erp_cust_az12;
    INSERT INTO silver.erp_cust_az12 (cid,bdate,gen)
    SELECT CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid FROM 4) ELSE cid END,
           CASE WHEN bdate > CURRENT_DATE THEN NULL ELSE bdate END,
           CASE UPPER(TRIM(gen)) WHEN 'M' THEN 'Male' WHEN 'MALE' THEN 'Male'
             WHEN 'F' THEN 'Female' WHEN 'FEMALE' THEN 'Female' ELSE 'n/a' END
    FROM bronze.erp_cust_az12;

    -- ERP LOCATIONS: normalize customer IDs and common country codes.
    TRUNCATE TABLE silver.erp_loc_a101;
    INSERT INTO silver.erp_loc_a101 (cid,cntry)
    SELECT REPLACE(cid,'-',''),
           CASE UPPER(TRIM(cntry)) WHEN 'DE' THEN 'Germany'
             WHEN 'US' THEN 'United States' WHEN 'USA' THEN 'United States'
             WHEN '' THEN 'n/a' ELSE COALESCE(NULLIF(TRIM(cntry),''),'n/a') END
    FROM bronze.erp_loc_a101;

    -- ERP CATEGORIES: no business transformations needed in this dataset.
    TRUNCATE TABLE silver.erp_px_cat_g1v2;
    INSERT INTO silver.erp_px_cat_g1v2 (id,cat,subcat,maintenance)
    SELECT id,cat,subcat,maintenance FROM bronze.erp_px_cat_g1v2;

    total_duration := EXTRACT(EPOCH FROM (clock_timestamp()-start_time));
    RAISE NOTICE 'Silver Layer Loading Completed';
    RAISE NOTICE 'Total Duration: % seconds',total_duration;
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'Error during Silver loading: %',SQLERRM;
    RAISE;
END;
$$;

-- Execute after creating the procedure:
-- CALL silver.load_silver();

