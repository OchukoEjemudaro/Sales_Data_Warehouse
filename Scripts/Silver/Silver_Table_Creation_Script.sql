
/*
===============================================================================
Script: Silver Layer Table Creation
Purpose:
    1. Drop existing Silver tables if they already exist.
    2. Create new Silver tables to store cleaned and transformed data.
    3. Add a data warehouse audit column to record when rows are inserted.

Important:
    - This script creates table structures; it does not load data.
    - Dropping an existing table deletes its data and table structure.
    - Data transformation and loading will be handled by separate ETL scripts.
===============================================================================
*/


-- ============================================================================
-- 1. CRM CUSTOMER INFORMATION
-- ============================================================================

-- Check whether the Silver customer table already exists.
-- 'U' means the object must be a user table.
-- If it exists, drop it before recreating it.
IF OBJECT_ID('silver.crm_cust_info', 'U') IS NOT NULL
    DROP TABLE silver.crm_cust_info;
GO

-- Create the Silver customer table.
CREATE TABLE silver.crm_cust_info (
    cst_id             INT,           -- Customer ID
    cst_key            NVARCHAR(50),  -- Customer business key
    cst_firstname      NVARCHAR(50),  -- Customer first name
    cst_lastname       NVARCHAR(50),  -- Customer last name
    cst_marital_status NVARCHAR(50),  -- Customer marital status
    cst_gndr           NVARCHAR(50),  -- Customer gender
    cst_create_date    DATE,          -- Customer creation date in the source
    dwh_create_date    DATETIME2 DEFAULT GETDATE()
    -- Date and time the row is inserted, if no value is supplied.
);
GO


-- ============================================================================
-- 2. CRM PRODUCT INFORMATION
-- ============================================================================

-- Drop the existing Silver product table if it exists.
IF OBJECT_ID('silver.crm_prd_info', 'U') IS NOT NULL
    DROP TABLE silver.crm_prd_info;
GO

-- Create the Silver product table.
CREATE TABLE silver.crm_prd_info (
    prd_id          INT,           -- Product ID
    cat_id          NVARCHAR(50),  -- Product category ID
    prd_key         NVARCHAR(50),  -- Product business key
    prd_nm          NVARCHAR(50),  -- Product name
    prd_cost        INT,           -- Product cost
    prd_line        NVARCHAR(50),  -- Product line
    prd_start_dt    DATE,          -- Product validity start date
    prd_end_dt      DATE,          -- Product validity end date
    dwh_create_date DATETIME2 DEFAULT GETDATE()
    -- Date and time the row is inserted, if no value is supplied.
);
GO


-- ============================================================================
-- 3. CRM SALES DETAILS
-- ============================================================================

-- Drop the existing Silver sales table if it exists.
IF OBJECT_ID('silver.crm_sales_details', 'U') IS NOT NULL
    DROP TABLE silver.crm_sales_details;
GO

-- Create the Silver sales table.
CREATE TABLE silver.crm_sales_details (
    sls_ord_num     NVARCHAR(50), -- Sales order number
    sls_prd_key     NVARCHAR(50), -- Product business key
    sls_cust_id     INT,          -- Customer ID
    sls_order_dt    DATE,         -- Order date
    sls_ship_dt     DATE,         -- Shipping date
    sls_due_dt      DATE,         -- Due date
    sls_sales       INT,          -- Sales amount
    sls_quantity    INT,          -- Quantity sold
    sls_price       INT,          -- Unit price
    dwh_create_date DATETIME2 DEFAULT GETDATE()
    -- Date and time the row is inserted, if no value is supplied.
);
GO


-- ============================================================================
-- 4. ERP CUSTOMER LOCATION
-- ============================================================================

-- Drop the existing Silver location table if it exists.
IF OBJECT_ID('silver.erp_loc_a101', 'U') IS NOT NULL
    DROP TABLE silver.erp_loc_a101;
GO

-- Create the Silver customer location table.
CREATE TABLE silver.erp_loc_a101 (
    cid             NVARCHAR(50), -- Customer identifier from the ERP source
    cntry           NVARCHAR(50), -- Country
    dwh_create_date DATETIME2 DEFAULT GETDATE()
    -- Date and time the row is inserted, if no value is supplied.
);
GO


-- ============================================================================
-- 5. ERP CUSTOMER DEMOGRAPHICS
-- ============================================================================

-- Drop the existing Silver ERP customer table if it exists.
IF OBJECT_ID('silver.erp_cust_az12', 'U') IS NOT NULL
    DROP TABLE silver.erp_cust_az12;
GO

-- Create the Silver ERP customer table.
CREATE TABLE silver.erp_cust_az12 (
    cid             NVARCHAR(50), -- Customer identifier from the ERP source
    bdate           DATE,          -- Customer birth date
    gen             NVARCHAR(50),  -- Gender
    dwh_create_date DATETIME2 DEFAULT GETDATE()
    -- Date and time the row is inserted, if no value is supplied.
);
GO


-- ============================================================================
-- 6. ERP PRODUCT CATEGORIES
-- ============================================================================

-- Drop the existing Silver product-category table if it exists.
IF OBJECT_ID('silver.erp_px_cat_g1v2', 'U') IS NOT NULL
    DROP TABLE silver.erp_px_cat_g1v2;
GO

-- Create the Silver ERP product-category table.
CREATE TABLE silver.erp_px_cat_g1v2 (
    id              NVARCHAR(50), -- Product/category identifier from the source
    cat             NVARCHAR(50), -- Category
    subcat          NVARCHAR(50), -- Subcategory
    maintenance     NVARCHAR(50), -- Maintenance information
    dwh_create_date DATETIME2 DEFAULT GETDATE()
    -- Date and time the row is inserted, if no value is supplied.
);
GO
