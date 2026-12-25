USE sales_analytics_db;

LOAD DATA LOCAL INFILE
'C:/path/to/your/project/data/cleaned/sales_mysql_test.csv'
INTO TABLE sales_import_test
CHARACTER SET utf8mb4
FIELDS
    TERMINATED BY ','
    ENCLOSED BY '"'
    ESCAPED BY '\\'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SHOW WARNINGS;