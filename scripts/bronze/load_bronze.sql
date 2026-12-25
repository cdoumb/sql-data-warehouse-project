/*
===============================================================================
 Script       : load_bronze.sql
 Project      : PostgreSQL Data Warehouse & Analytics
 Author       : Cheick Oumar DOUMBIA | ESMT Dakar
 Purpose      : Perform a full refresh of the six Bronze tables from CRM and
                ERP CSV files, preserving source values without transformations.
 Execution    : CALL bronze.load_bronze();
 Prerequisite : Run ddl_bronze.sql first. PostgreSQL must be able to read the
                specified files on the database server.
 Warning      : TRUNCATE removes existing Bronze rows before reloading them.
                Run the procedure only when all source CSVs are available.
===============================================================================
*/

CREATE OR REPLACE PROCEDURE bronze.load_bronze()
LANGUAGE plpgsql
AS $$
DECLARE
    -- Timestamps used to measure the complete Bronze loading duration.
    start_time TIMESTAMPTZ;
    end_time TIMESTAMPTZ;
    total_duration NUMERIC;

BEGIN
    start_time := clock_timestamp();

    RAISE NOTICE '================================';
    RAISE NOTICE 'Starting Bronze Layer Loading';
    RAISE NOTICE '================================';

    -- ====================================
    -- CRM SOURCE
    -- ====================================
    -- Full reload: clear each table, then import its original CSV contents.
    -- HEADER TRUE skips the first CSV row containing column names.

    RAISE NOTICE 'Loading CRM tables';

    -- CRM customer information.
    TRUNCATE TABLE bronze.crm_cust_info;

    COPY bronze.crm_cust_info
    FROM 'C:\data-warehouse\datasets\source_crm\cust_info.csv'
    WITH (FORMAT CSV, HEADER TRUE);

    -- CRM product information.
    TRUNCATE TABLE bronze.crm_prd_info;

    COPY bronze.crm_prd_info
    FROM 'C:\data-warehouse\datasets\source_crm\prd_info.csv'
    WITH (FORMAT CSV, HEADER TRUE);

    -- CRM sales transactions.
    TRUNCATE TABLE bronze.crm_sales_details;

    COPY bronze.crm_sales_details
    FROM 'C:\data-warehouse\datasets\source_crm\sales_details.csv'
    WITH (FORMAT CSV, HEADER TRUE);

    -- ====================================
    -- ERP SOURCE
    -- ====================================

    RAISE NOTICE 'Loading ERP tables';

    -- ERP customer attributes.
    TRUNCATE TABLE bronze.erp_cust_az12;

    COPY bronze.erp_cust_az12
    FROM 'C:\data-warehouse\datasets\source_erp\CUST_AZ12.csv'
    WITH (FORMAT CSV, HEADER TRUE);

    -- ERP customer locations.
    TRUNCATE TABLE bronze.erp_loc_a101;

    COPY bronze.erp_loc_a101
    FROM 'C:\data-warehouse\datasets\source_erp\LOC_A101.csv'
    WITH (FORMAT CSV, HEADER TRUE);

    -- ERP product categories.
    TRUNCATE TABLE bronze.erp_px_cat_g1v2;

    COPY bronze.erp_px_cat_g1v2
    FROM 'C:\data-warehouse\datasets\source_erp\PX_CAT_G1V2.csv'
    WITH (FORMAT CSV, HEADER TRUE);

    -- ====================================
    -- EXECUTION TIME
    -- ====================================
    -- Measure the elapsed time in seconds for the full loading procedure.

    end_time := clock_timestamp();

    total_duration :=
        EXTRACT(EPOCH FROM (end_time - start_time));

    RAISE NOTICE '================================';
    RAISE NOTICE 'Bronze Layer Loading Completed';
    RAISE NOTICE 'Total Duration: % seconds',
        total_duration;
    RAISE NOTICE '================================';

EXCEPTION
    WHEN OTHERS THEN
        -- Report the error and propagate it so the failed load is not
        -- mistaken for a successful refresh.
        RAISE NOTICE 'Error during Bronze loading';
        RAISE NOTICE 'Error message: %', SQLERRM;
        RAISE;

END;
$$;

-- Execute separately in pgAdmin Query Tool after creating the procedure:
-- CALL bronze.load_bronze();

-- Check the imported CRM customer row count:
-- SELECT COUNT(*) FROM bronze.crm_cust_info;

