/*
This script is intended for the initial transfer into an empty final sales table. 
Validation results must be reviewed before committing the transaction.
*/

USE sales_analytics_db;

START TRANSACTION;

INSERT INTO sales
SELECT *
FROM sales_import_test;

SELECT COUNT(*) AS total_rows
FROM sales;



SELECT
    COUNT(*) AS total_rows,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    SUM(quantity) AS total_quantity
FROM sales;

COMMIT;