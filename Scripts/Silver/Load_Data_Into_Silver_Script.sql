
/*
===============================================================================
STORED PROCEDURE: silver.load_silver

PURPOSE:
    Transform raw data from the Bronze layer and load the processed data
    into the Silver layer.

MAIN OPERATIONS:
    1. Read source data from Bronze tables.
    2. Remove duplicate customer records.
    3. Clean names and standardize categorical values.
    4. Transform product keys and derive product validity dates.
    5. Validate sales dates, sales amounts, and prices.
    6. Standardize customer identifiers, birth dates, genders, and countries.
    7. Load the transformed data into the Silver tables.

ERROR HANDLING:
    TRY...CATCH is used to catch runtime errors and print diagnostic details.

IMPORTANT:
    This procedure truncates and reloads the Silver tables. It does not
    explicitly start a transaction, so the entire Silver load is not
    guaranteed to roll back as one unit if an error occurs.
===============================================================================
*/


-- Create the procedure if it does not exist, or modify it if it does.
CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN

    -- TRY contains the transformations and loading operations.
    -- If a catchable runtime error occurs, execution moves to CATCH.
    BEGIN TRY


        -- ================================================================
        -- 1. LOAD SILVER CUSTOMER INFORMATION
        -- Source: Bronze.crm_cust_info
        -- Target: Silver.crm_cust_info
        -- ================================================================

        -- Remove all existing rows from the Silver customer table.
        -- The table structure remains, but its data is removed.
        TRUNCATE TABLE silver.crm_cust_info;

        -- Insert the selected and transformed customer data into Silver.
        INSERT INTO silver.crm_cust_info (
            cst_id,
            cst_key,
            cst_firstname,
            cst_lastname,
            cst_marital_status,
            cst_gndr,
            cst_create_date
        )
        SELECT
            cst_id,
            cst_key,

            -- TRIM removes leading and trailing spaces from first names.
            TRIM(cst_firstname) AS cst_firstname,

            -- TRIM removes leading and trailing spaces from last names.
            TRIM(cst_lastname) AS cst_lastname,

            -- Normalize marital status codes.
            -- UPPER handles inconsistent letter casing.
            -- TRIM removes surrounding spaces before comparison.
            -- Unknown or unexpected values become 'n/a'.
            CASE
                WHEN UPPER(TRIM(cst_marital_status)) = 'S'
                    THEN 'Single'
                WHEN UPPER(TRIM(cst_marital_status)) = 'M'
                    THEN 'Married'
                ELSE 'n/a'
            END AS cst_marital_status,

            -- Convert gender codes into descriptive values.
            -- Unknown, blank, or NULL values fall through to 'n/a'.
            CASE
                WHEN UPPER(TRIM(cst_gndr)) = 'F'
                    THEN 'Female'
                WHEN UPPER(TRIM(cst_gndr)) = 'M'
                    THEN 'Male'
                ELSE 'n/a'
            END AS cst_gndr,

            -- Preserve the original customer creation date.
            cst_create_date

        FROM (
            -- Create a temporary result set with a ranking for each
            -- customer ID. This derived table is not a physical table.
            SELECT
                *,

                -- ROW_NUMBER assigns a sequential number to each row
                -- within a customer ID group.
                --
                -- PARTITION BY cst_id creates a separate group for
                -- every customer ID.
                --
                -- ORDER BY cst_create_date DESC ranks the latest
                -- creation date first.
                --
                -- The newest-dated record receives flag_last = 1.
                ROW_NUMBER() OVER (
                    PARTITION BY cst_id
                    ORDER BY cst_create_date DESC
                ) AS flag_last

            FROM bronze.crm_cust_info

            -- Exclude records without a customer ID.
            WHERE cst_id IS NOT NULL

        ) t

        -- Keep only the first-ranked record for each customer ID.
        -- This removes duplicate IDs from the output.
        WHERE flag_last = 1;


        -- ================================================================
        -- 2. LOAD SILVER PRODUCT INFORMATION
        -- Source: Bronze.crm_prd_info
        -- Target: Silver.crm_prd_info
        -- ================================================================

        -- Clear existing Silver product records.
        TRUNCATE TABLE silver.crm_prd_info;

        -- Insert transformed product records.
        INSERT INTO silver.crm_prd_info (
            prd_id,
            cat_id,
            prd_key,
            prd_nm,
            prd_cost,
            prd_line,
            prd_start_dt,
            prd_end_dt
        )
        SELECT
            prd_id,

            -- Extract the first five characters of the product key,
            -- then replace hyphens with underscores to create cat_id.
            -- Example: AC-123 -> AC_12, if the first five characters
            -- of the source key are AC-12.
            REPLACE(
                SUBSTRING(prd_key, 1, 5),
                '-',
                '_'
            ) AS cat_id,

            -- Extract the product key starting at character position 7.
            -- This assumes the source key has a consistent structure.
            SUBSTRING(
                prd_key,
                7,
                LEN(prd_key)
            ) AS prd_key,

            -- Preserve the product name.
            prd_nm,

            -- Replace a missing product cost with zero.
            ISNULL(prd_cost, 0) AS prd_cost,

            -- Convert abbreviated product line codes into descriptive
            -- values. Trim spaces and standardize letter casing first.
            CASE
                WHEN UPPER(TRIM(prd_line)) = 'M'
                    THEN 'Mountain'
                WHEN UPPER(TRIM(prd_line)) = 'R'
                    THEN 'Road'
                WHEN UPPER(TRIM(prd_line)) = 'S'
                    THEN 'Other Sales'
                WHEN UPPER(TRIM(prd_line)) = 'T'
                    THEN 'Touring'
                ELSE 'n/a'
            END AS prd_line,

            -- Convert the source product start date into DATE.
            -- This assumes the source value can be converted to a
            -- character representation that SQL Server recognizes
            -- as a valid date.
            CAST(
                CAST(prd_start_dt AS VARCHAR) AS DATE
            ) AS prd_start_dt,

            -- LEAD retrieves the next start date for the same source
            -- product key, ordered by start date.
            --
            -- Subtracting one day is intended to make the current
            -- product record end the day before the next version begins.
            -- The final record in each group receives NULL because
            -- there is no next start date.
            --
            -- Review the data type of prd_start_dt: this expression
            -- must use valid SQL Server date arithmetic.
            CAST(
                LEAD(prd_start_dt) OVER (
                    PARTITION BY prd_key
                    ORDER BY prd_start_dt
                ) - 1 AS DATE
            ) AS prd_end_dt

        FROM bronze.crm_prd_info;


        -- ================================================================
        -- 3. LOAD SILVER SALES DETAILS
        -- Source: Bronze.crm_sales_details
        -- Target: Silver.crm_sales_details
        -- ================================================================

        -- Clear existing Silver sales records.
        TRUNCATE TABLE silver.crm_sales_details;

        -- Insert cleaned and validated sales records.
        INSERT INTO silver.crm_sales_details (
            sls_ord_num,
            sls_prd_key,
            sls_cust_id,
            sls_order_dt,
            sls_ship_dt,
            sls_due_dt,
            sls_sales,
            sls_quantity,
            sls_price
        )
        SELECT
            sls_ord_num,
            sls_prd_key,
            sls_cust_id,

            -- Validate the order date.
            -- A zero value or a value that is not eight characters
            -- long is treated as an invalid/missing date.
            -- Valid-looking values are converted to DATE.
            CASE
                WHEN sls_order_dt = 0
                    OR LEN(sls_order_dt) != 8
                    THEN NULL
                ELSE CAST(
                    CAST(sls_order_dt AS VARCHAR) AS DATE
                )
            END AS sls_order_dt,

            -- Apply the same validation and conversion to ship date.
            CASE
                WHEN sls_ship_dt = 0
                    OR LEN(sls_ship_dt) != 8
                    THEN NULL
                ELSE CAST(
                    CAST(sls_ship_dt AS VARCHAR) AS DATE
                )
            END AS sls_ship_dt,

            -- Apply the same validation and conversion to due date.
            CASE
                WHEN sls_due_dt = 0
                    OR LEN(sls_due_dt) != 8
                    THEN NULL
                ELSE CAST(
                    CAST(sls_due_dt AS VARCHAR) AS DATE
                )
            END AS sls_due_dt,

            -- Check whether the sales amount is missing, non-positive,
            -- or inconsistent with quantity multiplied by absolute price.
            --
            -- If any condition is true, calculate sales again.
            -- Otherwise, keep the original sales amount.
            CASE
                WHEN sls_sales IS NULL
                    OR sls_sales <= 0
                    OR sls_sales != sls_quantity * ABS(sls_price)
                    THEN sls_quantity * ABS(sls_price)
                ELSE sls_sales
            END AS sls_sales,

            -- Preserve the quantity sold.
            sls_quantity,

            -- If price is missing or non-positive, derive it by dividing
            -- sales by quantity. NULLIF prevents division by zero.
            -- Otherwise, keep the original price.
            CASE
                WHEN sls_price IS NULL OR sls_price <= 0
                    THEN sls_sales / NULLIF(sls_quantity, 0)
                ELSE sls_price
            END AS sls_price

        FROM bronze.crm_sales_details;


        -- ================================================================
        -- 4. LOAD SILVER ERP CUSTOMER INFORMATION
        -- Source: Bronze.erp_cust_az12
        -- Target: Silver.erp_cust_az12
        -- ================================================================

        -- Clear existing Silver ERP customer records.
        TRUNCATE TABLE silver.erp_cust_az12;

        -- Insert standardized ERP customer records.
        INSERT INTO silver.erp_cust_az12 (
            cid,
            bdate,
            gen
        )
        SELECT
            -- Remove the first three characters when the customer ID
            -- starts with 'NAS'.
            -- Otherwise, preserve the original customer ID.
            CASE
                WHEN cid LIKE 'NAS%'
                    THEN SUBSTRING(cid, 4, LEN(cid))
                ELSE cid
            END AS cid,

            -- A birth date later than the current date is invalid
            -- for this rule, so replace it with NULL.
            -- Valid dates and NULL values are otherwise preserved.
            CASE
                WHEN bdate > GETDATE()
                    THEN NULL
                ELSE bdate
            END AS bdate,

            -- Standardize gender values regardless of letter casing
            -- or surrounding spaces.
            -- Unrecognized values become 'n/a'.
            CASE
                WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE')
                    THEN 'Female'
                WHEN UPPER(TRIM(gen)) IN ('M', 'MALE')
                    THEN 'Male'
                ELSE 'n/a'
            END AS gen

        FROM bronze.erp_cust_az12;


        -- ================================================================
        -- 5. LOAD SILVER ERP CUSTOMER LOCATIONS
        -- Source: Bronze.erp_loc_a101
        -- Target: Silver.erp_loc_a101
        -- ================================================================

        -- Clear existing Silver location records.
        TRUNCATE TABLE silver.erp_loc_a101;

        -- Insert standardized customer location records.
        INSERT INTO silver.erp_loc_a101 (
            cid,
            cntry
        )
        SELECT
            -- Remove hyphens from the customer identifier.
            -- Example: '12-345' becomes '12345'.
            REPLACE(cid, '-', '') AS cid,

            -- Standardize selected country codes and handle missing
            -- or blank country values.
            CASE
                WHEN TRIM(cntry) = 'DE'
                    THEN 'Germany'
                WHEN TRIM(cntry) IN ('US', 'USA')
                    THEN 'United States'
                WHEN TRIM(cntry) = '' OR cntry IS NULL
                    THEN 'n/a'
                ELSE TRIM(cntry)
            END AS cntry

        FROM bronze.erp_loc_a101;


        -- ================================================================
        -- 6. LOAD SILVER ERP PRODUCT CATEGORIES
        -- Source: Bronze.erp_px_cat_g1v2
        -- Target: Silver.erp_px_cat_g1v2
        -- ================================================================

        -- Clear existing Silver product-category records.
        TRUNCATE TABLE silver.erp_px_cat_g1v2;

        -- Insert the selected columns into Silver.
        -- No additional cleaning or transformation is applied here.
        INSERT INTO silver.erp_px_cat_g1v2 (
            id,
            cat,
            subcat,
            maintenance
        )
        SELECT
            id,
            cat,
            subcat,
            maintenance
        FROM bronze.erp_px_cat_g1v2;


    -- End of the operations covered by TRY.
    END TRY

    -- CATCH runs when a catchable runtime error occurs in TRY.
    BEGIN CATCH

        -- Print a visual separator in the Messages output.
        PRINT '==========================================';

        -- Identify that an error occurred during the Silver load.
        PRINT 'ERROR OCCURRED DURING LOADING SILVER LAYER';

        -- Print the SQL Server error message.
        PRINT 'Error Message: ' + ERROR_MESSAGE();

        -- Print the numeric error code.
        PRINT 'Error Number: '
            + CAST(ERROR_NUMBER() AS NVARCHAR);

        -- Print the error state.
        PRINT 'Error State: '
            + CAST(ERROR_STATE() AS NVARCHAR);

        -- Print another separator.
        PRINT '==========================================';

    END CATCH

END;

