/*
===============================================================================
 Script       : ddl_bronze.sql
 Project      : PostgreSQL Data Warehouse & Analytics
 Author       : Cheick Oumar DOUMBIA | ESMT Dakar
 Purpose      : Create raw CRM and ERP tables in the Bronze schema.
 Requirements : Connect to the datawarehouse database before running.
 Safety       : CREATE TABLE IF NOT EXISTS does not delete existing records.
 Notes        : Column names follow the source CSV headers. Confirm CRM
                cust_info.csv column types and order against the original file.
===============================================================================
*/

CREATE SCHEMA IF NOT EXISTS bronze;

-- CRM: Customer information. Schema inferred from the course's source layout;
-- verify against your actual cust_info.csv before importing.
CREATE TABLE IF NOT EXISTS bronze.crm_cust_info (
    cst_id INTEGER,
    cst_key VARCHAR(50),
    cst_firstname VARCHAR(50),
    cst_lastname VARCHAR(50),
    cst_marital_status VARCHAR(50),
    cst_gndr VARCHAR(50),
    cst_create_date DATE
);

-- CRM: Products. NULL cost/end dates are permitted in raw source data.
CREATE TABLE IF NOT EXISTS bronze.crm_prd_info (
    prd_id INTEGER,
    prd_key VARCHAR(50),
    prd_nm VARCHAR(100),
    prd_cost INTEGER,
    prd_line VARCHAR(10),
    prd_start_dt DATE,
    prd_end_dt DATE
);

-- CRM: Sales. Source dates are YYYYMMDD numbers; convert in Silver, not Bronze.
CREATE TABLE IF NOT EXISTS bronze.crm_sales_details (
    sls_ord_num VARCHAR(50),
    sls_prd_key VARCHAR(50),
    sls_cust_id INTEGER,
    sls_order_dt INTEGER,
    sls_ship_dt INTEGER,
    sls_due_dt INTEGER,
    sls_sales INTEGER,
    sls_quantity INTEGER,
    sls_price INTEGER
);

-- ERP: Customer birth date and gender.
CREATE TABLE IF NOT EXISTS bronze.erp_cust_az12 (
    cid VARCHAR(50),
    bdate DATE,
    gen VARCHAR(10)
);

-- ERP: Customer country.
CREATE TABLE IF NOT EXISTS bronze.erp_loc_a101 (
    cid VARCHAR(50),
    cntry VARCHAR(50)
);

-- ERP: Product categories.
CREATE TABLE IF NOT EXISTS bronze.erp_px_cat_g1v2 (
    id VARCHAR(50),
    cat VARCHAR(50),
    subcat VARCHAR(50),
    maintenance VARCHAR(10)
);

-- Verify the tables after creation.
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'bronze' AND table_type = 'BASE TABLE'
ORDER BY table_name;

