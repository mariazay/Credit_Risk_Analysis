-- Create database 'bank_db'
CREATE DATABASE IF NOT EXISTS bank_db; 

USE bank_db;

-- Create table for the temporary loading of updated data
CREATE TABLE IF NOT EXISTS clients_staging (
	id 						INT PRIMARY KEY,
    age 					DECIMAL(4, 1),
    job 					VARCHAR(20),
    marital 				VARCHAR(20),
    education 				VARCHAR(20),
    `default` 				VARCHAR(10),
    balance 				INT,
    housing 				VARCHAR(10),
    loan 					VARCHAR(10),
    contact 				VARCHAR(20),
    `day` 					INT,
    `month` 				VARCHAR(20),
    duration 				INT,
    campaign 				INT,
    pdays 					INT,
    previous 				INT,
    poutcome 				VARCHAR(20),
    deposit 				VARCHAR(10)
);


-- Create table for the credit risk analysis
CREATE TABLE credit_risk_analysis (
    id         				INT UNSIGNED NOT NULL PRIMARY KEY,
    age      				TINYINT UNSIGNED,
    job 					VARCHAR(20),
	marital 				VARCHAR(20),
	education 				VARCHAR(20),
    balance    			 	DECIMAL(10,2),
    housing 				VARCHAR(20),
	loan 					VARCHAR(10),
    deposit 				VARCHAR(10),
    `default`				VARCHAR(10),
    has_debt				INT,
    debt_category			VARCHAR(20)
);

-- Create table with the latest financial data
CREATE TABLE IF NOT EXISTS clients_current (
    id                          INT PRIMARY KEY,
    age                         DECIMAL(4, 1),
    job                         VARCHAR(20),
    marital                     VARCHAR(20),
    education                   VARCHAR(20),
    `default`                   VARCHAR(10),
    balance                     INT,
    housing                     VARCHAR(10),
    loan                        VARCHAR(10),
    deposit                     VARCHAR(10),
    has_debt                    INT,
    debt_category               VARCHAR(20),
    first_seen_snapshot_date    DATE,
    last_seen_snapshot_date     DATE
);


-- Create table for historical data
CREATE TABLE IF NOT EXISTS clients_history (
    id                          INT,
    age                         DECIMAL(4, 1),
    job                         VARCHAR(20),
    marital                     VARCHAR(20),
    education                   VARCHAR(20),
    `default`                   VARCHAR(10),
    balance                     INT,
    housing                     VARCHAR(10),
    loan                        VARCHAR(10),
    deposit                     VARCHAR(10),
    has_debt                    INT,
    debt_category               VARCHAR(20),
    snapshot_date               DATE,
    is_observed_in_source       TINYINT NOT NULL DEFAULT 1,

    PRIMARY KEY (id, snapshot_date)
);