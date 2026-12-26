# Sales Analytics ETL Pipeline

## Project Highlights

- Processed and validated 9,994 retail sales records.
- Developed Python/Pandas ETL transformations and data quality checks.
- Implemented MySQL staging and final tables.
- Resolved CSV import failures involving embedded quotation marks.
- Reconciled sales, profit, quantity, and record counts.
- Developed six analytical SQL queries using CTEs and window functions.

## 1. Project Overview

This project demonstrates the development of a batch Extract, Transform, and Load (ETL) pipeline using Python, Pandas, and MySQL.

The pipeline processes retail sales transaction data from the Sample Superstore dataset, applies data quality validations, transforms the source records, and loads validated data into a MySQL database for analytical reporting.

The project focuses on:

- Data extraction and transformation
- Automated data quality validation
- Relational database design
- Staging and final table loading
- Source-to-target data reconciliation
- Analytical SQL and business insights

The objective is to demonstrate practical data engineering skills through a reproducible, end-to-end batch processing workflow.

The Python extraction and transformation processes are scripted, while the MySQL loading and reconciliation steps are executed manually through SQL scripts.

## 2. Technologies Used

| Technology | Purpose |
|---|---|
| Python | ETL scripting and validation |
| Pandas | Data cleaning, transformation, and profiling |
| MySQL | Relational database storage and analytical queries |
| MySQL Workbench | SQL development and database management |
| Visual Studio Code | Development environment |
| Jupyter Notebook | Exploratory data analysis |
| GitHub | Version control and project presentation |

## 3. Dataset

**Dataset:** Sample Superstore Sales Dataset

The dataset contains retail sales transactions, including customer information, products, order dates, shipping dates, sales amounts, quantities, discounts, and profits.

### Source Data Characteristics

- Original records: 9,994
- Original columns: 21
- Unique customers: 793
- Unique orders: 5,009
- Product categories: 3
- Sales regions: 4

The source CSV is read using `cp1252` encoding to correctly interpret its original character representation.

During transformation, an additional column named `shipping_days` is created by calculating the difference between shipping and order dates.

The resulting cleaned dataset contains 9,994 records and 22 columns.

The original source file is preserved without modification.

### Dataset Source

The dataset was downloaded from Kaggle:

**Dataset:** Superstore Dataset - Final

**Source:** https://www.kaggle.com/datasets/vivek468/superstore-dataset-final

**Dataset contributor:** vivek468

The original dataset is not included in this repository.

To reproduce the project:

1. Visit the Kaggle dataset page.
2. Download the dataset.
3. Extract the downloaded archive if necessary.
4. Locate the Superstore CSV file.
5. Rename the file to `Superstore.csv` if necessary.
6. Place it inside `data/raw/`.

The Python ETL script expects the file at:

`data/raw/Superstore.csv`

The source file should contain 9,994 records and 21 columns.

The ETL script reads the CSV using `cp1252` encoding.

Generated cleaned datasets are excluded from version control because they can be recreated by running the Python ETL script.

## 4. ETL Pipeline Architecture

The project implements a batch ETL pipeline that extracts raw sales data, validates and transforms records, and loads them into MySQL for analytical reporting.

### Pipeline Workflow

1. **Extract:** Read the original Superstore CSV using Python and Pandas.
2. **Validate:** Apply automated data quality checks to identify invalid records.
3. **Transform:** Convert date columns, standardize column names, and calculate shipping duration.
4. **Export:** Generate cleaned CSV files, including a MySQL-compatible export.
5. **Stage:** Import the MySQL-compatible CSV into the `sales_import_test` table using `LOAD DATA LOCAL INFILE`.
6. **Validate Staging:** Verify record counts, unique identifiers, shipping durations, and financial aggregates.
7. **Load Final Table:** Transfer validated records into the `sales` table using a MySQL transaction.
8. **Reconcile:** Compare source and target aggregates and perform targeted record-level checks.
9. **Analyze:** Execute SQL queries to generate sales performance and profitability insights.

### Pipeline Architecture

```text
Raw Superstore CSV
        |
        v
Python / Pandas ETL
        |
        v
Data Quality Validation
        |
        v
Data Transformation
        |
        v
Cleaned CSV Exports
        |
        v
MySQL Staging Table (sales_import_test)
        |
        v
SQL Validation
        |
        v
MySQL Final Table (sales)
        |
        v
Analytical SQL Queries
        |
        v
Business Insights
```

The Python ETL process is scripted, while database loading, SQL reconciliation, and analytical queries are executed manually.

## 5. Data Quality and Validation

Data quality checks are implemented to prevent invalid records from progressing through the ETL pipeline.

The Python script raises a `ValueError` when critical validation rules are violated.

### Automated Python Validations

| Validation | Business Rule |
|---|---|
| Required columns | Critical source columns must exist |
| Critical missing values | Required business fields must not contain null values |
| Row ID uniqueness | Duplicate Row IDs are not permitted |
| Order ID completeness | Order IDs must not be null |
| Quantity | Quantity must be greater than zero |
| Sales | Sales must be greater than zero |
| Discount | Discount must be between 0 and 1 |
| Shipping duration | Shipping days cannot be negative |

Date columns are converted using an explicitly defined date format. Invalid date formats cause the transformation to fail.

### Data Quality Investigation

During exploratory analysis, inconsistencies were identified in the relationship between Product IDs and Product Names.

Some Product IDs were associated with multiple product descriptions, while certain product names appeared under different Product IDs.

These records were not automatically deleted or modified because the correct business rules could not be established from the available data.

The issue is documented as a known source-data limitation.

### Profit Validation

Negative profits are not automatically rejected.

The dataset contains:

- 1,871 records with negative profit
- 65 records with zero profit

Negative profit may represent legitimate business losses, discounts, or pricing decisions.

These records are retained for analytical investigation.

## 6. MySQL Database Design

The project uses a MySQL database named `sales_analytics_db`.

Two tables were created:

### Staging Table: sales_import_test

The staging table receives records imported from the MySQL-compatible CSV.

It allows imported data to be examined before transferring records into the final analytical table.

### Final Table: sales

The final table stores validated sales records used for analytical SQL queries.

### Schema Characteristics

- Total columns: 22
- Primary key: `row_id`
- Sales and profit: `DECIMAL(14,4)`
- Order and shipping dates: `DATE`
- Quantity and shipping duration: `INT`
- Text attributes: `VARCHAR`
- Storage engine: InnoDB

Both tables use matching column structures to support the staging-to-final transfer.

The SQL scripts required to create, populate, validate, and query these tables are stored in the `sql/` directory.

## 7. Data Loading and Reconciliation

### MySQL Staging Import

The cleaned data is exported into a MySQL-compatible CSV using explicit quoting and escaping settings.

The file is loaded into `sales_import_test` using `LOAD DATA LOCAL INFILE`.

The import configuration specifies:

- UTF-8-compatible character encoding
- Comma-separated fields
- Double-quoted field enclosures
- Backslash escaping
- Newline record termination
- Header-row exclusion

### Final Table Loading

After validating the staging data, records are transferred into the final `sales` table using a MySQL transaction.

The transaction includes:

1. Starting a transaction.
2. Inserting records from the staging table.
3. Reviewing record counts and financial aggregates.
4. Committing the transaction.

The final loading script is intended for an initially empty final table and is not designed for repeated execution against an already populated table.

### Source-to-Target Reconciliation

The project verifies that the loaded records match the expected source totals.

| Metric | Verified Result |
|---|---:|
| Total records | 9,994 |
| Unique Row IDs | 9,994 |
| Total sales | 2,297,200.8603 |
| Total profit | 286,397.0217 |
| Total quantity | 37,873 |
| Missing Order IDs | 0 |
| Negative shipping durations | 0 |

Financial aggregates were reconciled between Python and MySQL.

Additionally, six selected records were compared between Python and MySQL:

- Row ID 1
- Row ID 33
- Row ID 77
- Row ID 106
- Row ID 138
- Row ID 9994

The comparison included record identifiers, financial values, quantities, and shipping duration.

All six sampled records matched.

This represents targeted record-level reconciliation rather than a complete field-by-field comparison of all records.

## 8. Analytical SQL and Business Insights

Six analytical SQL queries were developed to examine sales performance and profitability.

### Analytical Queries

1. Regional sales performance
2. Category profitability
3. Top 10 products by revenue
4. Monthly sales trends and month-over-month growth
5. Regional product category ranking
6. Top customers by revenue

The queries demonstrate:

- Aggregations and grouping
- Common Table Expressions (CTEs)
- Window functions
- `LAG()`
- `DENSE_RANK()`
- Distinct counting
- Financial calculations

### Key Business Insights

#### Regional Performance

The West region generated the highest revenue:

- Total sales: approximately $725,458
- Total profit: approximately $108,418

The Central region generated approximately $501,240 in sales but only $39,706 in profit.

This suggests that regional revenue and profitability should be evaluated separately.

#### Category Profitability

Technology and Office Supplies achieved profit margins of approximately 17.40% and 17.04%, respectively.

Furniture generated approximately $742,000 in sales but achieved a profit margin of only 2.49%.

This suggests that Furniture profitability warrants further investigation.

#### Product Performance

The Canon imageCLASS 2200 Advanced Copier generated approximately $61,600 in revenue and $25,200 in profit.

However, some high-revenue products generated losses.

For example, the Cisco TelePresence System EX90 generated approximately $22,638 in revenue but recorded a loss of approximately $1,811.

This demonstrates why revenue alone is insufficient for evaluating product performance.

#### Monthly Sales Trends

Monthly sales were analyzed using the `LAG()` window function.

November 2017 generated approximately $118,448 in sales, representing a month-over-month increase of approximately 52.29%.

Monthly growth rates should be interpreted carefully because percentage changes can be exaggerated when the previous month's sales are relatively low.

#### Regional Product Preferences

Technology generated the highest category revenue in the Central, East, and South regions.

Furniture ranked first in the West region.

These differences may justify further investigation into regional product demand.

## 9. Challenges and Solutions

### Challenge: Incomplete CSV Import

The initial attempt to import the cleaned dataset using MySQL Workbench's Table Data Import Wizard was unsuccessful.

Only 135 records were imported from the expected 9,994 records.

Investigation identified problematic records containing embedded quotation marks within product descriptions.

Examples included product names containing inch measurements.

These quotation marks caused CSV parsing problems, resulting in incorrect field interpretation.

### Investigation

The troubleshooting process included:

1. Identifying missing Row IDs.
2. Inspecting problematic product descriptions.
3. Investigating CSV quoting and escaping behavior.
4. Reviewing MySQL import settings.
5. Creating a dedicated MySQL-compatible CSV export.
6. Importing the file using `LOAD DATA LOCAL INFILE`.
7. Validating imported records and financial totals.

### Resolution

The Python CSV export was configured with explicit quoting and backslash escaping.

The MySQL import statement used corresponding field enclosure and escape settings.

The revised process successfully loaded all 9,994 records without reported import warnings.

Previously problematic records were also successfully imported.

### Engineering Lesson

Successful execution of an import operation does not guarantee that all expected records were loaded correctly.

Record counts, data quality checks, and financial reconciliation are necessary to verify data integrity.

## 10. Project Structure

```text
sales-analytics-pipeline/
|
|-- data/
|   |-- raw/
|   |   |-- Superstore.csv
|   |
|   |-- cleaned/
|   |   |-- sales_cleaned.csv
|   |   |-- sales_mysql_test.csv
|   |
|   |-- reports/
|
|-- notebooks/
|   |-- 01_data_exploration.ipynb
|
|-- scripts/
|   |-- data_cleaning.py
|
|-- sql/
|   |-- 01_create_sales_table.sql
|   |-- 02_create_staging_table.sql
|   |-- 03_load_staging_data.sql
|   |-- 04_validate_sales_import.sql
|   |-- 05_load_final_sales.sql
|   |-- 06_sales_analytics.sql
|
|-- docs/
|
|-- tests/
|
|-- README.md
|
|-- requirements.txt
```

The project-specific Python virtual environment is excluded from the intended GitHub repository.

## 11. How to Run the Project

### Prerequisites

- Python
- MySQL Server
- MySQL Workbench
- Required Python libraries listed in `requirements.txt`

### Step 1: Set Up the Python Environment

Create and activate a Python virtual environment.

Install the required libraries:

```bash
pip install -r requirements.txt
```

### Step 2: Prepare the Source Data

Place the original `Superstore.csv` file inside:

`data/raw/`

### Step 3: Execute the Python ETL Script

From the project root, run:

```bash
python scripts/data_cleaning.py
```

The script validates and transforms the source data.

It generates:

- `data/cleaned/sales_cleaned.csv`
- `data/cleaned/sales_mysql_test.csv`

### Step 4: Create the MySQL Database and Tables

Create the database:

```sql
CREATE DATABASE sales_analytics_db;
```

Execute the table creation scripts:

1. `01_create_sales_table.sql`
2. `02_create_staging_table.sql`

### Step 5: Import Staging Data

Open `03_load_staging_data.sql`.

Update the local CSV path to match your environment.

Execute the import statement using MySQL Workbench.

The MySQL client and server must permit `LOAD DATA LOCAL INFILE`.

### Step 6: Validate the Staging Data

Execute `04_validate_sales_import.sql`.

Review the results before proceeding.

Confirm that the imported record counts and financial aggregates match the expected values.

### Step 7: Load the Final Table

Execute `05_load_final_sales.sql`.

This script is intended for an initially empty final table.

Review the validation results before committing the transaction.

Do not rerun the insertion against an already populated final table without an appropriate reload strategy.

### Step 8: Execute Analytical Queries

Run `06_sales_analytics.sql`.

The queries generate regional, category, product, customer, and monthly sales performance results.

## 12. Known Limitations and Future Improvements

### Current Limitations

- Database loading requires manual execution of SQL scripts.
- The pipeline does not include automated scheduling.
- The final loading process is not designed for repeated incremental loads.
- Data quality failures raise exceptions but are not recorded in a structured logging system.
- The project does not include automated unit tests.
- Record-level reconciliation was performed on selected samples rather than every field of every record.
- Product ID and Product Name inconsistencies remain unresolved pending business-rule clarification.
- Analytical queries operate on a single sales table rather than a dimensional data warehouse.

### Potential Future Improvements

- Automate database loading using a Python MySQL connector.
- Introduce reusable automated tests using pytest.
- Implement structured logging and validation reports.
- Develop an incremental loading strategy.
- Improve transaction handling and rerun safety.
- Introduce dimensional modeling for analytical reporting.
- Explore cloud-based pipeline execution using Azure or Databricks.

## 13. Project Summary

This project demonstrates the development of a Python and MySQL batch ETL pipeline for retail sales analytics.

It covers source-data profiling, automated validation, transformation, database loading, reconciliation, and analytical SQL.

A significant part of the project involved investigating and resolving CSV import problems caused by embedded quotation marks in product descriptions.

The final pipeline successfully processed and loaded 9,994 records, with matching financial aggregates between Python and MySQL.

The project provides practical experience with data quality, ETL troubleshooting, relational database operations, and analytical reporting.
