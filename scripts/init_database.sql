/*
=========================================================
Script: init_database.sql

Project: PostgreSQL Data Warehouse

Author: Cheick Oumar DOUMBIA

Purpose:
    Initialize the PostgreSQL Data Warehouse schemas.

    This script creates the Bronze, Silver and Gold
    schemas if they do not already exist.

Warning:
    Run this script while connected to the
    datawarehouse database.

    This script does not delete existing data.
=========================================================
*/

CREATE SCHEMA IF NOT EXISTS bronze;

CREATE SCHEMA IF NOT EXISTS silver;

CREATE SCHEMA IF NOT EXISTS gold;
