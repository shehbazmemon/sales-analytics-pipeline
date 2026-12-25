# =====================
# Configuration
# =====================

from pathlib import Path
import pandas as pd
import csv


# Project root
PROJECT_ROOT = Path(__file__).resolve().parent.parent

# Raw data path
RAW_FILE = PROJECT_ROOT / "data" / "raw" / "Superstore.csv"

print("Reading:", RAW_FILE)


# =====================
# Extract
# =====================


# Load data
df = pd.read_csv(
    RAW_FILE,
    encoding="cp1252"
)

print("Dataset loaded successfully")
print("Shape:", df.shape)




# =====================
# Data Quality Validation
# =====================

# Checking for missing required columns

required_columns = [
    "Row ID",
    "Order ID",
    "Order Date",
    "Ship Date",
    "Sales",
    "Profit",
    "Quantity"
]

req_col_set = set(required_columns)

curr_col_set = set(df.columns)

missing_sets = req_col_set - curr_col_set

if missing_sets:
    raise ValueError(
        f"Missing columns detected. The missing columns are: {missing_sets}"
    )

print("Validation Passed: All required columns are present.")

# Checking missing values in critical Columns

critical_columns = [
    "Row ID",
    "Order ID",
    "Order Date",
    "Ship Date",
    "Sales",
    "Quantity",
    "Profit"
]

null_counts = df[critical_columns].isnull().sum()

missing_values_in_col = null_counts[null_counts > 0].index.tolist()

if missing_values_in_col:
    raise ValueError(
        f"Validation Failed: Missing values detected in columns: {missing_values_in_col}"
    )

print("Validation Passed: No missing values in critical columns.")


# Numeric Validation of numeric columns

Invalid_quantity = (df["Quantity"] <= 0).any()

if Invalid_quantity:
    raise ValueError(
        "Invalid Quantity value detected"
    )

print("\nQuantity Column validated successfully")


Invalid_sales = (df["Sales"] <= 0).any()

if Invalid_sales:
    raise ValueError(
        "Invalid Sales value detected"
    )

print("\nSales Column validated successfully")


Invalid_discount = (
    (df["Discount"] < 0) |
    (df["Discount"] > 1)
).any()

if Invalid_discount:
    raise ValueError(
        "Invalid Discount value detected"
    )

print("\nDiscount Column validated successfully")


# Validation: No duplicate Row IDs
if df["Row ID"].duplicated().any():
    raise ValueError(
        "\nValidation Failed: Duplicate Row IDs found."
    )

print("\nValidation Passed: No duplicate Row IDs.")


# Validation: No missing Order IDs
if df["Order ID"].isnull().any():
    raise ValueError(
        "\nValidation Failed: Missing Order IDs found."
    )

print("\nValidation Passed: No missing Order IDs.")



# =====================
# Transformations
# =====================


# Convert date columns
df["Order Date"] = pd.to_datetime(
    df["Order Date"],
    format="%m/%d/%Y"
)

df["Ship Date"] = pd.to_datetime(
    df["Ship Date"],
    format="%m/%d/%Y"
)

# Create derived column
df["shipping_days"] = (
    df["Ship Date"] - df["Order Date"]
).dt.days

# Standardize column names

df.columns = (
    df.columns
    .str.strip()
    .str.lower()
    .str.replace(" ", "_", regex=False)
    .str.replace("-", "_", regex=False)
)

print("\nStandardized Column Names:")
print(df.columns.tolist())



# =====================
# Business Validation
# =====================


# Validation: Shipping days cannot be negative
if (df["shipping_days"] < 0).any():
    raise ValueError(
        "\nValidation Failed: Negative shipping days found."
    )

print("\nValidation Passed: No negative shipping days.")


# =====================
# Reporting / Logging
# =====================


# Validation output
print("\nDate Column Types:")
print(df[["order_date", "ship_date"]].dtypes)

print("\nShipping Days Summary:")
print(df["shipping_days"].describe())


# =====================
# Load Cleaned Data
# =====================

# Create cleaned data path
CLEANED_FILE = (
    PROJECT_ROOT
    / "data"
    / "cleaned"
    / "sales_cleaned.csv"
)

# Save cleaned dataset
df.to_csv(
    CLEANED_FILE,
    index=False
)

print("\nCleaned dataset saved to:")
print(CLEANED_FILE)

# Create MySQL test export path
MYSQL_TEST_FILE = (
    PROJECT_ROOT
    / "data"
    / "cleaned"
    / "sales_mysql_test.csv"
)

# Export using backslash escaping
df.to_csv(
    MYSQL_TEST_FILE,
    index=False,
    encoding="utf-8",
    quoting=csv.QUOTE_NONNUMERIC,
    escapechar="\\",
    doublequote=False,
    lineterminator="\n"
)

print("\nMySQL test CSV created:")
print(MYSQL_TEST_FILE)