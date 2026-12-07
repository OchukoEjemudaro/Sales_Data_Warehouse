/*
================================================================================
BRONZE LAYER TABLE CREATION SCRIPT
================================================================================

Purpose:
    This script creates the tables required in the Bronze layer of the
    Data_Warehouse.

    The Bronze layer is used to store raw/initially ingested data from
    source systems such as CRM and ERP.

IMPORTANT:
    Before creating each table, the script checks whether the table already
    exists.

    If the table exists:
        1. The existing table is dropped.
        2. All data currently stored in that table is permanently deleted.
        3. A new empty table is created using the structure defined below.

    If the table does not exist:
        The script simply creates the table.

    Therefore, this script is designed to REBUILD the Bronze tables from
    scratch.

    This approach is useful in a DEVELOPMENT/LEARNING environment when
    refreshing the Bronze layer from source data.

    CAUTION:
    Do not run this script against production tables without understanding
    the consequences, because existing data in these tables will be deleted.
================================================================================
*/


/*
--------------------------------------------------------------------------------
1. SELECT THE DATA_WAREHOUSE DATABASE
--------------------------------------------------------------------------------

The USE statement tells SQL Server that all subsequent database objects
should be created inside the Data_Warehouse database.
*/

USE Data_Warehouse
GO


/*
================================================================================
CRM CUSTOMER INFORMATION
================================================================================
*/


/*
--------------------------------------------------------------------------------
2. CHECK IF Bronze.crm_cust_info EXISTS
--------------------------------------------------------------------------------

OBJECT_ID() returns the object ID of a database object.

The second parameter 'U' means:
    U = User Table

Therefore, this condition checks whether Bronze.crm_cust_info is an
existing user table.

IF the table exists:
    DROP TABLE deletes the table and ALL data stored inside it.

This allows us to recreate the table with a clean structure.
*/

IF OBJECT_ID('Bronze.crm_cust_info', 'U') IS NOT NULL
BEGIN

    DROP TABLE Bronze.crm_cust_info

END
GO


/*
--------------------------------------------------------------------------------
3. CREATE Bronze.crm_cust_info
--------------------------------------------------------------------------------

This table stores customer information coming from the CRM source system.

Columns:
    cst_id              - Customer ID
    cst_key             - Customer business/source key
    cst_firstname       - Customer first name
    cst_lastname        - Customer last name
    cst_marital_status  - Customer marital status
    cst_gndr            - Customer gender
    cst_create_date     - Date the customer record was created
*/

CREATE TABLE Bronze.crm_cust_info
(
    cst_id INT,
    cst_key VARCHAR(50),
    cst_firstname VARCHAR(50),
    cst_lastname VARCHAR(40),
    cst_marital_status VARCHAR(50),
    cst_gndr VARCHAR(50),
    cst_create_date DATE
)
GO


/*
================================================================================
CRM PRODUCT INFORMATION
================================================================================
*/


/*
--------------------------------------------------------------------------------
4. CHECK IF Bronze.crm_prd_info EXISTS
--------------------------------------------------------------------------------

If the table already exists, it is dropped together with all the data
stored inside it.

The table will then be recreated below.
*/

IF OBJECT_ID('Bronze.crm_prd_info', 'U') IS NOT NULL
BEGIN

    DROP TABLE Bronze.crm_prd_info

END
GO


/*
--------------------------------------------------------------------------------
5. CREATE Bronze.crm_prd_info
--------------------------------------------------------------------------------

This table stores product information coming from the CRM source system.

Columns:
    prd_id       - Product ID
    prd_key      - Product business/source key
    prd_nm       - Product name
    prd_cost     - Product cost
    prd_line     - Product line/category
    prd_start_dt - Product validity/start date
    prd_end_dt   - Product validity/end date
*/

CREATE TABLE Bronze.crm_prd_info
(
    prd_id INT,
    prd_key VARCHAR(50),
    prd_nm VARCHAR(50),
    prd_cost INT,
    prd_line VARCHAR(50),
    prd_start_dt DATE,
    prd_end_dt DATE
)
GO


/*
================================================================================
CRM SALES INFORMATION
================================================================================
*/


/*
--------------------------------------------------------------------------------
6. CHECK IF Bronze.crm_sales_details EXISTS
--------------------------------------------------------------------------------

If the table exists, DROP TABLE removes the existing table and all
data stored in it.

A new empty version of the table will then be created.
*/

IF OBJECT_ID('Bronze.crm_sales_details', 'U') IS NOT NULL
BEGIN

    DROP TABLE Bronze.crm_sales_details

END
GO


/*
--------------------------------------------------------------------------------
7. CREATE Bronze.crm_sales_details
--------------------------------------------------------------------------------

This table stores sales transaction information from the CRM source system.

Columns:
    sls_ord_num  - Sales order number
    sls_prd_key  - Product key associated with the sale
    sls_cust_id  - Customer ID associated with the sale
    sls_order_dt - Sales order date
    sls_ship_dt  - Shipment date
    sls_due_dt   - Due date
    sls_sales    - Sales amount
    sls_quantity - Quantity sold
    sls_price    - Selling price
*/

CREATE TABLE Bronze.crm_sales_details
(
    sls_ord_num VARCHAR(50),
    sls_prd_key VARCHAR(50),
    sls_cust_id INT,
    sls_order_dt INT,
    sls_ship_dt INT,
    sls_due_dt DATE,
    sls_sales INT,
    sls_quantity INT,
    sls_price INT
)
GO


/*
================================================================================
ERP CUSTOMER INFORMATION
================================================================================
*/


/*
--------------------------------------------------------------------------------
8. CHECK IF Bronze.erp_CUST_AZ12 EXISTS
--------------------------------------------------------------------------------

If the table exists, it is dropped before being recreated.

This means all existing records in the table will be deleted.
*/

IF OBJECT_ID('Bronze.erp_CUST_AZ12', 'U') IS NOT NULL
BEGIN

    DROP TABLE Bronze.erp_CUST_AZ12

END
GO


/*
--------------------------------------------------------------------------------
9. CREATE Bronze.erp_CUST_AZ12
--------------------------------------------------------------------------------

This table stores customer-related information coming from an ERP source.

Columns:
    CID  - Customer identifier
    BDATE - Customer birth date
    GEN  - Customer gender
*/

CREATE TABLE Bronze.erp_CUST_AZ12
(
    CID VARCHAR(50),
    BDATE DATE,
    GEN VARCHAR(50)
)
GO


/*
================================================================================
ERP CUSTOMER LOCATION INFORMATION
================================================================================
*/


/*
--------------------------------------------------------------------------------
10. CHECK IF Bronze.erp_LOC_A101 EXISTS
--------------------------------------------------------------------------------

If the table already exists, it is dropped along with all of its data.
*/

IF OBJECT_ID('Bronze.erp_LOC_A101', 'U') IS NOT NULL
BEGIN

    DROP TABLE Bronze.erp_LOC_A101

END
GO


/*
--------------------------------------------------------------------------------
11. CREATE Bronze.erp_LOC_A101
--------------------------------------------------------------------------------

This table stores customer location/country information from the ERP source.

Columns:
    CID   - Customer identifier
    CNTRY - Customer country
*/

CREATE TABLE Bronze.erp_LOC_A101
(
    CID VARCHAR(50),
    CNTRY VARCHAR(50)
)
GO


/*
================================================================================
ERP PRODUCT CATEGORY INFORMATION
================================================================================
*/


/*
--------------------------------------------------------------------------------
12. CHECK IF Bronze.erp_PX_CAT_G1V2 EXISTS
--------------------------------------------------------------------------------

If the table already exists, it is dropped along with all data stored
inside it.

The table will then be recreated below.
*/

IF OBJECT_ID('Bronze.erp_PX_CAT_G1V2', 'U') IS NOT NULL
BEGIN

    DROP TABLE Bronze.erp_PX_CAT_G1V2

END
GO


/*
--------------------------------------------------------------------------------
13. CREATE Bronze.erp_PX_CAT_G1V2
--------------------------------------------------------------------------------

This table stores product category information from the ERP source.

Columns:
    ID           - Product/category identifier
    CAT          - Category
    SUBCAT       - Subcategory
    MAINTENANCE  - Maintenance information
*/

CREATE TABLE Bronze.erp_PX_CAT_G1V2
(
    ID VARCHAR(50),
    CAT VARCHAR(50),
    SUBCAT VARCHAR(50),
    MAINTENANCE VARCHAR(50)
)
GO
