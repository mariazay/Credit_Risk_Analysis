USE bank_db;

-- Show the number of id and uniqe id
SELECT COUNT(id) AS records, COUNT(DISTINCT id) AS unique_clients
FROM clients_staging;


-- NULL check
SELECT
  COUNT(*) AS total,
  SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END) AS null_age,
  SUM(CASE WHEN job IS NULL THEN 1 ELSE 0 END) AS null_job,
  SUM(CASE WHEN marital IS NULL THEN 1 ELSE 0 END) AS null_marital,
  SUM(CASE WHEN education IS NULL THEN 1 ELSE 0 END) AS null_education,
  SUM(CASE WHEN `default` IS NULL THEN 1 ELSE 0 END) AS null_default,
  SUM(CASE WHEN balance IS NULL THEN 1 ELSE 0 END) AS null_balance,
  SUM(CASE WHEN housing IS NULL THEN 1 ELSE 0 END) AS null_housing,
  SUM(CASE WHEN loan IS NULL THEN 1 ELSE 0 END) AS null_loan
FROM clients_staging;


-- Check the automatic conversion of missing values ​​when loading a file
SELECT SUM(age=0), 
		SUM(marital=''), 
		SUM(education='')
FROM clients_current;


-- Dublicates check

-- Check full dublicates
SELECT *
FROM (
		SELECT *,
           ROW_NUMBER() OVER (PARTITION BY age, job, marital, education, balance, housing, 
						loan, contact, day, month, duration, campaign) AS rn
      FROM clients_staging
) t
WHERE rn > 1;


-- Check dublicates by analitical features
SELECT
    age,
    job,
    marital,
    education,
    balance,
    housing,
    loan,
	deposit,
    `default`,
    COUNT(*) AS record_count
FROM clients_staging
GROUP BY
    age,
    job,
    marital,
    education,
    balance,
    housing,
    loan,
    deposit,
    `default`
HAVING COUNT(*) > 1
ORDER BY record_count DESC;


-- Check the number of `default` dublicates by analitical features
SELECT
    age,
    job,
    marital,
    education,
    balance,
    housing,
    loan, 
	deposit,
    `default`,
    COUNT(*) AS group_size,
    SUM(`default`='yes') AS default_count,
    COUNT(*) - SUM(`default`='yes') AS non_default_count
FROM clients_staging
GROUP BY
    age,
    job,
    marital,
    education,
    balance,
    housing,
    loan, 
	deposit,
	`default`
HAVING COUNT(*) > 1
ORDER BY group_size DESC;


-- Check the number of groups that have different `default` values
SELECT
    COUNT(*) AS duplicated_groups,
    SUM(CASE
        WHEN default_variations > 1 THEN 1
        ELSE 0
    END) AS mixed_default_groups,
    SUM(CASE
        WHEN default_variations = 1 THEN 1
        ELSE 0
    END) AS identical_default_groups
FROM (
    SELECT
        age,
        job,
        marital,
        education,
        balance,
        housing,
        loan,
        COUNT(DISTINCT `default`) AS default_variations
    FROM clients_staging
    GROUP BY
        age,
        job,
        marital,
        education,
        balance,
        housing,
        loan
    HAVING COUNT(*) > 1
) AS duplicate_groups;


-- Check the number of repeated, by analitical features, rows devided by `default` value
SELECT
    `default`,
    COUNT(*) AS total_records,
    COUNT(DISTINCT CONCAT(
        age, '|', job, '|', marital, '|',
        education, '|', balance, '|', housing, '|', loan
    )) AS unique_feature_combinations,
    COUNT(*) - COUNT(DISTINCT CONCAT(
        age, '|', job, '|', marital, '|',
        education, '|', balance, '|', housing, '|', loan
    )) AS repeated_records
FROM clients_staging
GROUP BY `default`;
