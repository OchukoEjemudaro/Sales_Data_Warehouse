/* 
================================================================================
DATA WAREHOUSE DATABASE SETUP
================================================================================

Purpose:
    This script creates the Data_Warehouse database and sets up the
    Bronze, Silver, and Gold schemas.

IMPORTANT:
    If the Data_Warehouse database already exists, the script will:

        1. Set the database to SINGLE_USER mode.
        2. Immediately disconnect other users/connections.
        3. Roll back any active transactions.
        4. DROP (delete) the entire database.
        5. CREATE a new, empty Data_Warehouse database.
        6. Create the Bronze, Silver, and Gold schemas.

    Therefore, ALL existing data, tables, views, stored procedures,
    and other objects inside Data_Warehouse will be permanently deleted.

    This approach is useful in a DEVELOPMENT/LEARNING environment when
    we want to completely rebuild the data warehouse from scratch.

    DO NOT RUN THIS SCRIPT AGAINST A PRODUCTION DATABASE unless you
    intentionally want to delete and rebuild the entire database.
================================================================================
*/


/*
--------------------------------------------------------------------------------
1. CHECK IF THE DATA_WAREHOUSE DATABASE EXISTS
--------------------------------------------------------------------------------

sys.databases is a SQL Server system catalog view that contains information
about databases on the SQL Server instance.

The IF EXISTS statement checks whether a database named 'Data_Warehouse'
already exists.
*/

IF EXISTS (
    SELECT TOP 1 *
    FROM SYS.DATABASES
    WHERE NAME = 'Data_Warehouse'
)
BEGIN

    /*
    ------------------------------------------------------------------------
    2. IF THE DATABASE EXISTS, SET IT TO SINGLE_USER MODE
    ------------------------------------------------------------------------

    SINGLE_USER:
        Allows only one connection to the database.

    WITH ROLLBACK IMMEDIATE:
        Immediately terminates existing connections to the database and
        rolls back any active/uncommitted transactions.

    This is necessary because SQL Server may not allow us to DROP the
    database while other users or applications are connected to it.
    */

    ALTER DATABASE Data_Warehouse
    SET SINGLE_USER WITH ROLLBACK IMMEDIATE


    /*
    ------------------------------------------------------------------------
    3. DROP THE EXISTING DATABASE
    ------------------------------------------------------------------------

    DROP DATABASE permanently deletes the Data_Warehouse database.

    This means all objects and data inside the database are deleted,
    including:

        - Tables
        - Data
        - Views
        - Stored Procedures
        - Functions
        - Schemas
        - Other database objects

    Therefore, running this script when Data_Warehouse already exists
    will DESTROY the existing database before creating a new one.
    */

    DROP DATABASE Data_Warehouse
END


/*
--------------------------------------------------------------------------------
4. IF THE DATABASE DOES NOT EXIST, CREATE IT
--------------------------------------------------------------------------------

If the IF EXISTS condition above is FALSE, this ELSE block executes.

A new, empty Data_Warehouse database will be created.
*/

ELSE
BEGIN

    CREATE DATABASE Data_Warehouse

END
GO


/*
--------------------------------------------------------------------------------
5. SWITCH TO THE DATA_WAREHOUSE DATABASE
--------------------------------------------------------------------------------

The USE statement tells SQL Server that the following commands should
be executed within the Data_Warehouse database.
*/

USE Data_Warehouse
GO


/*
--------------------------------------------------------------------------------
6. CREATE THE BRONZE SCHEMA
--------------------------------------------------------------------------------

The Bronze schema is created as a logical container within the
Data_Warehouse database.

The Bronze layer is typically used to store raw or initially ingested
data from source systems.

This script only creates the schema. The tables that will exist inside
the Bronze schema are created separately in the Bronze table creation
scripts.
*/

CREATE SCHEMA Bronze
GO


/*
--------------------------------------------------------------------------------
7. CREATE THE SILVER SCHEMA
--------------------------------------------------------------------------------

The Silver schema is created as a logical container within the
Data_Warehouse database.

The Silver layer is typically used to store cleaned, transformed,
standardized, and integrated data.

This script only creates the schema. The tables that will exist inside
the Silver schema are created separately in the Silver table creation
scripts.
*/

CREATE SCHEMA Silver
GO


/*
--------------------------------------------------------------------------------
8. CREATE THE GOLD SCHEMA
--------------------------------------------------------------------------------

The Gold schema is created as a logical container within the
Data_Warehouse database.

The Gold layer is typically used to store business-ready and
analytics-ready data.

This may include transformed data, dimensional models, fact tables,
aggregations, and other datasets prepared for reporting and analysis.

This script only creates the schema. The tables that will exist inside
the Gold schema are created separately in the Gold table creation
scripts.
*/

CREATE SCHEMA Gold
GO
