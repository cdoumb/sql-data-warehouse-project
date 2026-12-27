/*
===============================================================================
 Script  : quality_checks_gold.sql
 Project : PostgreSQL Data Warehouse & Analytics
 Author  : Cheick Oumar DOUMBIA | ESMT Dakar
 Purpose : Validate Gold dimension uniqueness and fact relationships.
 Note    : These are read-only diagnostics. Review any returned anomalies.
===============================================================================
*/

-- 1. Review row counts of the Gold views.
SELECT 'dim_customers' AS view_name, COUNT(*) AS row_count FROM gold.dim_customers
UNION ALL SELECT 'dim_products', COUNT(*) FROM gold.dim_products
UNION ALL SELECT 'fact_sales', COUNT(*) FROM gold.fact_sales;

-- 2. Check business identifiers remain unique after CRM/ERP joins.
-- Expected: zero rows.
SELECT customer_id, COUNT(*) AS occurrences
FROM gold.dim_customers GROUP BY customer_id HAVING COUNT(*) > 1;

SELECT product_number, COUNT(*) AS occurrences
FROM gold.dim_products GROUP BY product_number HAVING COUNT(*) > 1;

-- 3. Check for missing lookup keys in the sales fact.
-- Expected: zero rows if every sale matches a customer and current product.
SELECT COUNT(*) AS sales_without_customer
FROM gold.fact_sales WHERE customer_key IS NULL;

SELECT COUNT(*) AS sales_without_product
FROM gold.fact_sales WHERE product_key IS NULL;

-- 4. Check whether joins duplicated sales rows.
-- Compare totals and investigate differences before using reports.
SELECT
    (SELECT COUNT(*) FROM silver.crm_sales_details) AS silver_sales_rows,
    (SELECT COUNT(*) FROM gold.fact_sales) AS gold_sales_rows;

-- 5. Inspect the dimension values used for reporting.
SELECT DISTINCT gender FROM gold.dim_customers ORDER BY gender;
SELECT DISTINCT category FROM gold.dim_products ORDER BY category;

-- 6. Confirm each non-null foreign key resolves to a dimension.
SELECT COUNT(*) AS orphan_customer_keys
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c ON f.customer_key = c.customer_key
WHERE f.customer_key IS NOT NULL AND c.customer_key IS NULL;

SELECT COUNT(*) AS orphan_product_keys
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p ON f.product_key = p.product_key
WHERE f.product_key IS NOT NULL AND p.product_key IS NULL;
