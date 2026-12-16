USE bank_db;

-- Clear the analytical table before loading the latest snapshot
TRUNCATE TABLE credit_risk_analysis;

INSERT INTO credit_risk_analysis (
    id,
    age,
    job,
    marital,
    education,
    balance,
    housing,
    loan,
    deposit,
    `default`,
    has_debt,
    debt_category
)
SELECT
    id,
    age,
    job,
    marital,
    education,
    balance,
    housing,
    loan,
    deposit,
    `default`,
    CASE
        WHEN loan = 'yes' OR housing = 'yes' THEN 1
        ELSE 0
    END AS has_debt,
    CASE
        WHEN loan = 'yes' AND housing = 'yes'
            THEN 'Loan + Housing'
        WHEN loan = 'yes'
            THEN 'Loan Only'
        WHEN housing = 'yes'
            THEN 'Housing Only'
        ELSE 'No Debt'
    END AS debt_category
FROM clients_staging;


-- Describe the table
DESCRIBE credit_risk_analysis;


--  Show 10 rows
SELECT *
FROM credit_risk_analysis
ORDER BY id DESC
LIMIT 10;
