USE sales_analytics_db;

CREATE TABLE sales_import_test (
    row_id INT NOT NULL PRIMARY KEY,
    order_id VARCHAR(30),
    order_date DATE,
    ship_date DATE,
    ship_mode VARCHAR(50),
    customer_id VARCHAR(30),
    customer_name VARCHAR(255),
    segment VARCHAR(50),
    country VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(10),
    region VARCHAR(50),
    product_id VARCHAR(30),
    category VARCHAR(100),
    sub_category VARCHAR(100),
    product_name VARCHAR(500),
    sales DECIMAL(14,4),
    quantity INT,
    discount DECIMAL(5,2),
    profit DECIMAL(14,4),
    shipping_days INT
)
ENGINE=InnoDB
DEFAULT CHARSET=utf8mb4
COLLATE=utf8mb4_0900_ai_ci;