USE bank_db;


-- Set the actual snapshot date
SET @snapshot_date = '2026-06-08'; 

START TRANSACTION;

-- Step 1: Update existing clients
UPDATE clients_current AS cc
JOIN credit_risk_analysis AS cra
    ON cc.id = cra.id
SET
    cc.age = cra.age,
    cc.job = cra.job,
    cc.marital = cra.marital,
    cc.education = cra.education,
    cc.balance = cra.balance,
    cc.housing = cra.housing,
    cc.loan = cra.loan,
    cc.deposit = cra.deposit,
    cc.`default` = cra.`default`,
    cc.has_debt = cra.has_debt,
    cc.debt_category = cra.debt_category,
    cc.last_seen_snapshot_date = @snapshot_date
WHERE cc.id > 0;

-- Step 2: Insert new clients
INSERT INTO clients_current (
    id,
    age,
    job,
    marital,
    education,
    balance,
    housing,
    loan,
    `default`,
    deposit,
    has_debt,
    debt_category,
    first_seen_snapshot_date,
    last_seen_snapshot_date
)
SELECT
    cra.id,
    cra.age,
    cra.job,
    cra.marital,
    cra.education,
    cra.balance,
    cra.housing,
    cra.loan,
    cra.`default`,
    cra.deposit,
    cra.has_debt,
    cra.debt_category,
    @snapshot_date,
    @snapshot_date
FROM credit_risk_analysis AS cra
LEFT JOIN clients_current AS cc
    ON cra.id = cc.id
WHERE cc.id IS NULL;


-- Step 3: Remove existing records for this snapshot date.
-- This makes the script safe to rerun for the same date.
DELETE FROM clients_history
WHERE snapshot_date = @snapshot_date
	AND id <> 0;


-- Step 4: Save only clients present in the current source dataset.
INSERT INTO clients_history (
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
    debt_category,
    snapshot_date,
    is_observed_in_source
)
SELECT
    cra.id,
    cra.age,
    cra.job,
    cra.marital,
    cra.education,
    cra.balance,
    cra.housing,
    cra.loan,
    cra.deposit,
    cra.`default`,
    cra.has_debt,
    cra.debt_category,
    @snapshot_date,
    1
FROM credit_risk_analysis AS cra;

COMMIT;

-- If there is an error
-- ROLLBACK;


-- Check tha data
SELECT COUNT(*)
FROM clients_history;


SELECT *
FROM clients_history
ORDER BY id DESC
LIMIT 10;


SELECT *
FROM clients_current
ORDER BY id DESC
LIMIT 10;
