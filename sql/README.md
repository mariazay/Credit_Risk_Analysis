# SQL Scripts – Credit Risk Analysis

This directory contains SQL scripts for database setup, data import, data quality assessment, analytical data preparation, historical data management, and weekly credit risk KPI monitoring.

The SQL workflow is designed to process weekly client data snapshots while preserving historical records and tracking changes in customer information over time.

## Database Structure

The database consists of four main tables:

| Table | Description |
|---|---|
| 'clients_staging' | Temporary table used to import the latest weekly CSV file. |
| 'credit_risk_analysis' | Analytical dataset containing selected client attributes and derived debt indicators. |
| 'clients_current' | Stores the latest known information for each client. |
| 'clients_history' | Stores historical client snapshots, including an indicator of whether each client was present in the source file. |

### Weekly Data Management

Each weekly CSV file is expected to contain a full client snapshot, including unchanged records, updated records, and newly added clients.

The historical data management process follows these principles:

- Existing client records are updated when new information is available.
- New clients are added to 'clients_current'.
- Clients missing from the latest CSV file are retained with their last known information, as their absence cannot be assumed to indicate that they have left the client base.
- After updating 'clients_current', a full snapshot of the table is stored in 'clients_history' for each reporting date. This includes both clients present in the latest source file and clients whose latest known information is retained because they are absent from that file.
- The 'is_observed_in_source' field indicates whether a client was present in the corresponding weekly source file:
  - "1" – the client was present in the source file.
  - "0" – the client was absent, and their last known information was retained.

This approach preserves historical continuity while distinguishing newly observed data from previously recorded information.

## SQL Workflow

The scripts should be executed in the following order:

| Script | Description |
|---|---|
| '01_database_setup.sql' | Creates the database and the required tables. |
| '02_data_import.sql' | Clears the staging table and imports the latest weekly CSV file. |
| '03_data_exploration.sql' | Inspects the structure and sample records of the imported data. |
| '04_data_quality_checks.sql' | Performs data quality checks, including missing values, invalid numeric values, duplicate records, and target consistency. |
| '05_data_preparation.sql' | Rebuilds the analytical dataset from the latest staging data, applies the required data types, and creates derived debt indicators. |
| '06_snapshot_history.sql' | Updates existing client records in 'clients_current', inserts new clients, retains clients missing from the latest source file with their last known information, and then stores the entire updated 'clients_current' table as a historical snapshot in 'clients_history'. |
| '07_weekly_kpi_analysis.sql' | Creates and queries a view for monitoring credit risk KPIs over time. |

## Script Details

### 01 – Database Setup

Creates the 'bank' database and the tables required for the data processing workflow:

- 'clients_staging'
- 'credit_risk_analysis'
- 'clients_current'
- 'clients_history'

Defines the data types, primary keys, and other required table structures.

**Execution:** Run once during initial project setup.

### 02 – Data Import

Prepares the staging table for a new data import and loads the latest weekly CSV file.

The staging table is refreshed before each import.

**Execution:** Run for every new weekly data snapshot.

### 03 – Initial Data Exploration

Performs an initial inspection of the imported dataset, including:

- Column names and data types.
- Sample records.
- General dataset structure.

**Execution:** Run during initial exploration and whenever a new source format needs to be investigated.

### 04 – Data Quality Assessment

Checks the imported data for potential quality issues, including:

- Total record count and unique client IDs.
- Missing values.
- Invalid numeric values.
- Duplicate records.
- Consistency of target values across identical analytical feature combinations.
- Repeated feature combinations by target value.

These checks help identify potential data issues before the preparation and historical loading stages.

**Execution:** Run for every new weekly data snapshot before proceeding with data preparation.

### 05 – Data Preparation

Rebuilds the 'credit_risk_analysis' table using the latest records from 'clients_staging'.

The script:

- Clears the previous contents of the analytical table.
- Inserts all records from the latest staging dataset.
- Uses predefined column data types to ensure consistent analytical data structures.
- Selects the client attributes relevant to credit risk analysis.
- Creates two derived variables:
  - 'has_debt' – indicates whether a client has a housing or personal loan.
  - 'debt_category' – classifies clients into "Loan + Housing", "Loan Only', "Housing Only", or "No Debt".

Marketing-related variables are excluded from the analytical dataset.

**Execution:** Run for every new weekly data snapshot after completing data quality checks.

### 06 – Snapshot History Management

Maintains the current client records and historical snapshots.

The script:

1. Updates existing clients in clients_current using the latest available information from credit_risk_analysis.
2. Inserts newly identified clients into clients_current.
3. Retains clients who are absent from the latest source file, preserving their last known information in clients_current.
4. Updates the last_seen_snapshot_date for clients present in the current source file.
5. Records the entire updated clients_current table in clients_history for the current reporting date, including clients absent from the latest source file.
6. Uses snapshot_date to identify each historical snapshot.
7. Sets is_observed_in_source to 1 for clients present in the current CSV file and 0 for clients whose last known information was carried forward.

As a result, clients_history contains a complete record of the known client base for each reporting date, while is_observed_in_source distinguishes clients observed in the latest source file from those retained from previous snapshots.

Execution: Run for every new weekly data snapshot after data preparation.

### 07 – Weekly KPI Analysis

Creates a database view for monitoring key credit risk indicators over time.

The KPI analysis includes:

- Total number of known clients.
- Number of clients observed in the current source file.
- Number of clients missing from the current source file.
- Number of clients with a default status.
- Default rate among clients observed in the source.
- Average client balance.

The distinction between observed clients and clients whose information was carried forward is important for interpreting weekly KPI trends and avoiding misleading conclusions based on incomplete source data.

**Execution:** Run during initial setup and update the view definition if the KPI calculation logic changes. Query the view to monitor weekly performance.

## Execution Order

### Initial Setup

Run the scripts in the following order:

1. '01_database_setup.sql'
2. '02_data_import.sql'
3. '03_data_exploration.sql'
4. '04_data_quality_checks.sql'
5. '05_data_preparation.sql'
6. '06_snapshot_history.sql'
7. '07_weekly_kpi_analysis.sql'

### Weekly Data Update

For each new weekly CSV file:

1. Import the latest dataset using '02_data_import.sql'.
2. Inspect the imported data if necessary using '03_data_exploration.sql'.
3. Perform data quality checks using '04_data_quality_checks.sql'.
4. Rebuild the analytical dataset using '05_data_preparation.sql'.
5. Update current records and save the historical snapshot using '06_snapshot_history.sql'.
6. Query the KPI view using '07_weekly_kpi_analysis.sql'.

**Important:** Data quality checks should be completed before updating the current and historical tables. The snapshot date should represent the reporting date of the source data rather than necessarily the date on which the scripts are executed.

## Historical Data Considerations


Client IDs are persistent across weekly snapshots and are used to identify the same clients over time.

The 'clients_current' table stores the latest known information for each client. Existing records are updated when new information is available, while newly identified clients are inserted. Clients missing from a weekly source file are retained with their last known information.

The 'clients_history' table stores a full snapshot of 'clients_current' for each reporting date. Therefore, each snapshot includes both clients present in the corresponding weekly CSV file and clients whose information was carried forward from previous snapshots.

The 'is_observed_in_source' field distinguishes between these two groups:

- "1" — the client was present in the corresponding weekly source file.
- "0" — the client was absent from the source file, and their last known information was retained.

This approach preserves historical continuity and makes it possible to distinguish changes in the known client base from temporary absences in source data.