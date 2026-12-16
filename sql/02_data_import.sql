USE bank_db;

-- Set the variable to load the data from the local store
SET GLOBAL local_infile = 1;
SHOW GLOBAL VARIABLES LIKE 'local_infile';


-- Clean the table before loading the updated data
TRUNCATE TABLE clients_staging;


-- Load data from csv-file to the table 'clients_staging'
LOAD DATA LOCAL 
INFILE 'data/training/2026-25-05_raw.csv'
INTO TABLE clients_staging
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n' 
IGNORE 1 LINES;

