USE sales_analytics_db;

-- Check total records
SELECT COUNT(*) AS total_rows
FROM sales_import_test;

-- Check unique Row IDs
SELECT COUNT(DISTINCT row_id) AS unique_row_ids
FROM sales_import_test;

-- Check missing Order IDs
SELECT COUNT(*) AS missing_order_ids
FROM sales_import_test
WHERE order_id IS NULL;

-- Check negative shipping days
SELECT COUNT(*) AS invalid_shipping_days
FROM sales_import_test
WHERE shipping_days < 0;

-- ============================
-- Financial Reconciliation
-- ============================

SELECT
    COUNT(*) AS total_rows,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(quantity) AS total_quantity
FROM sales_import_test;