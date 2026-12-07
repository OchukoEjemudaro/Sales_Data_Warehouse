sql
-- ============================================================
-- Stored Procedure: Bronze.Load_Bronze
-- Purpose:
--     Loads raw data from CSV files into the Bronze layer.
--
--     The procedure:
--     1. Starts a transaction.
--     2. Clears existing Bronze data.
--     3. Loads fresh data from CSV files using BULK INSERT.
--     4. Commits everything if all loads succeed.
--     5. Rolls everything back if an error occurs.
--     6. Records the error in ETL_Error_Log.
--
-- Important:
--     This procedure is designed for the Bronze layer, where
--     data is initially loaded from source files.
-- ============================================================

CREATE PROC Bronze.Load_Bronze 
AS 
 
BEGIN 

    -- ========================================================
    -- TRY BLOCK
    -- Contains the ETL operations that we expect to execute.
    -- If an error occurs anywhere inside this block, SQL Server
    -- transfers control to the CATCH block.
    -- ========================================================
    BEGIN TRY 

        -- ====================================================
        -- Start a transaction.
        --
        -- All operations after this point become part of the
        -- same transaction.
        --
        -- If everything succeeds:
        --     COMMIT TRANSACTION permanently applies the changes.
        --
        -- If something fails:
        --     ROLLBACK TRANSACTION reverses the changes made
        --     within the transaction.
        -- ====================================================
        BEGIN TRANSACTION 
 
            -- =================================================
            -- Remove all existing data from the Bronze customer
            -- table before loading the latest source data.
            --
            -- TRUNCATE removes all rows but keeps the table
            -- structure.
            -- =================================================
            TRUNCATE TABLE Bronze.crm_cust_info 
 
            -- =================================================
            -- Load customer data from the CSV file into the
            -- Bronze customer table.
            --
            -- FORMAT = 'CSV'
            --     Tells SQL Server that the source file follows
            --     CSV formatting rules.
            --
            -- FIRSTROW = 2
            --     Starts loading from row 2 because row 1 is
            --     assumed to contain column headers.
            --
            -- FIELDTERMINATOR = ','
            --     Specifies comma as the column separator.
            --
            -- TABLOCK
            --     Requests a table-level lock during the bulk
            --     load, which can improve bulk-loading
            --     performance.
            -- =================================================
            BULK INSERT Bronze.crm_cust_info 
            FROM 'C:\Ochuko\Courses\Data Engineering\Data Warehouse\Project\SQL DWH Project\Source_CRM\cust_info.csv' 
            WITH  
                ( 
                    FORMAT = 'CSV', 
                    FIRSTROW = 2, 
                    FIELDTERMINATOR = ',', 
                    TABLOCK 
                ) 
 
 
            -- =================================================
            -- Clear the existing product data before loading
            -- the latest source data.
            -- =================================================
            TRUNCATE TABLE Bronze.crm_prd_info 
 
            -- =================================================
            -- Load product data from the CSV file.
            -- =================================================
            BULK INSERT Bronze.crm_prd_info 
            FROM 'C:\Ochuko\Courses\Data Engineering\Data Warehouse\Project\SQL DWH Project\Source_CRM\prd_info.csv' 
            WITH  
                ( 
                    FORMAT = 'CSV', 
                    FIRSTROW = 2, 
                    FIELDTERMINATOR = ',', 
                    TABLOCK 
                ) 
 
 
            -- =================================================
            -- Clear the existing sales data before loading
            -- the latest source data.
            -- =================================================
            TRUNCATE TABLE Bronze.crm_sales_details 
 
            -- =================================================
            -- Load sales transaction data from the CSV file.
            -- =================================================
            BULK INSERT Bronze.crm_sales_details 
            FROM 'C:\Ochuko\Courses\Data Engineering\Data Warehouse\Project\SQL DWH Project\Source_CRM\sales_details.csv' 
            WITH  
                ( 
                    FORMAT = 'CSV', 
                    FIRSTROW = 2, 
                    FIELDTERMINATOR = ',', 
                    TABLOCK 
                ) 
 
 
            -- =================================================
            -- Clear the existing ERP customer data before
            -- loading the latest source data.
            -- =================================================
            TRUNCATE TABLE Bronze.erp_CUST_AZ12 
 
            -- =================================================
            -- Load ERP customer data from the CSV file.
            -- =================================================
            BULK INSERT Bronze.erp_CUST_AZ12 
            FROM 'C:\Ochuko\Courses\Data Engineering\Data Warehouse\Project\SQL DWH Project\Source_ERP\CUST_AZ12.csv' 
            WITH  
                ( 
                    FORMAT = 'CSV', 
                    FIRSTROW = 2, 
                    FIELDTERMINATOR = ',', 
                    TABLOCK 
                ) 
 
 
            -- =================================================
            -- Clear the existing ERP location data before
            -- loading the latest source data.
            -- =================================================
            TRUNCATE TABLE Bronze.erp_LOC_A101 
 
            -- =================================================
            -- Load ERP location data from the CSV file.
            -- =================================================
            BULK INSERT Bronze.erp_LOC_A101 
            FROM 'C:\Ochuko\Courses\Data Engineering\Data Warehouse\Project\SQL DWH Project\Source_ERP\LOC_A101.csv' 
            WITH  
                ( 
                    FORMAT = 'CSV', 
                    FIRSTROW = 2, 
                    FIELDTERMINATOR = ',', 
                    TABLOCK 
                ) 
 
 
            -- =================================================
            -- Clear the existing ERP product-category data
            -- before loading the latest source data.
            -- =================================================
            TRUNCATE TABLE Bronze.erp_PX_CAT_G1V2 
 
            -- =================================================
            -- Load ERP product-category data from the CSV file.
            -- =================================================
            BULK INSERT Bronze.erp_PX_CAT_G1V2 
            FROM 'C:\Ochuko\Courses\Data Engineering\Data Warehouse\Project\SQL DWH Project\Source_ERP\PX_CAT_G1V2.csv' 
            WITH  
                ( 
                    FORMAT = 'CSV', 
                    FIRSTROW = 2, 
                    FIELDTERMINATOR = ',', 
                    TABLOCK 
                ) 


        -- ====================================================
        -- If every operation above succeeds, commit the
        -- transaction.
        --
        -- This makes all the changes permanent.
        --
        -- If any BULK INSERT fails before this point, execution
        -- jumps to the CATCH block instead and this COMMIT is
        -- never reached.
        -- ====================================================
        COMMIT TRANSACTION     
 
 
    -- ========================================================
    -- CATCH BLOCK
    --
    -- Runs when an error occurs inside the TRY block.
    --
    -- Example:
    --     A CSV contains invalid data that cannot be inserted
    --     into the target table.
    -- ========================================================
    END TRY             

    BEGIN CATCH 


        -- ====================================================
        -- Check whether there is an active transaction.
        --
        -- @@TRANCOUNT tells us how many active transactions
        -- currently exist.
        --
        -- If it is greater than 0, rollback the transaction.
        --
        -- This protects the procedure from attempting to
        -- ROLLBACK when there is no active transaction.
        -- ====================================================
        IF @@TRANCOUNT > 0 
            ROLLBACK TRANSACTION 
 
 
        -- ====================================================
        -- Store the name of the ETL process.
        --
        -- This value will be written to ETL_Error_Log so that
        -- we know which ETL process experienced the error.
        -- ====================================================
        DECLARE @ETL_Name VARCHAR(50) 
        SET @ETL_Name = 'Load_Bronze' 
 
 
        -- ====================================================
        -- Record information about the error in ETL_Error_Log.
        --
        -- ERROR_LINE()
        --     Returns the line where the error occurred.
        --
        -- ERROR_MESSAGE()
        --     Returns the actual error message.
        --
        -- ERROR_STATE()
        --     Returns the error state.
        --
        -- ERROR_SEVERITY()
        --     Returns the severity level of the error.
        --
        -- ERROR_NUMBER()
        --     Returns the SQL Server error number.
        --
        -- ERROR_PROCEDURE()
        --     Returns the procedure in which the error occurred.
        --
        -- GETDATE()
        --     Records the date and time when the error occurred.
        --
        -- 'Failed'
        --     Records the ETL execution status.
        -- ====================================================
        INSERT INTO ETL_Error_Log 
        (
            ETL_Name, 
            Error_Line, 
            Error_Message, 
            Error_State, 
            Error_Severity, 
            Error_Number, 
            Error_Procedure, 
            ETL_Load_Time, 
            ETL_Status 
        ) 
        VALUES
        (    
            @ETL_Name,  
            ERROR_LINE(), 
            ERROR_MESSAGE(), 
            ERROR_STATE(), 
            ERROR_SEVERITY(), 
            ERROR_NUMBER(), 
            ERROR_PROCEDURE(), 
            GETDATE(), 
            'Failed' 
        ) 
 
    END CATCH 

END

