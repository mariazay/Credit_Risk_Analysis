USE bank_db;


-- Create VIEW with aggregated data
CREATE OR REPLACE VIEW vw_snapshot_kpi AS
SELECT
    snapshot_date,
    COUNT(DISTINCT id) AS total_clients,
    SUM(CASE WHEN `default` = 'yes' THEN 1 ELSE 0 END)
        AS default_cases,
    ROUND(
        100.0 * SUM(CASE WHEN `default` = 'yes' THEN 1 ELSE 0 END)
        / NULLIF(COUNT(DISTINCT id), 0),
        2
    ) AS observed_default_rate,
    SUM(CASE WHEN has_debt = 1 THEN 1 ELSE 0 END)
        AS clients_with_debt,
    ROUND(
        100.0 * SUM(CASE WHEN has_debt = 1 THEN 1 ELSE 0 END)
        / NULLIF(COUNT(DISTINCT id), 0),
        2
    ) AS debt_ownership_rate,
    ROUND(AVG(balance), 2) AS average_balance
FROM clients_history
WHERE is_observed_in_source = 1
GROUP BY snapshot_date;


-- Create VIEW with count of new clients
CREATE OR REPLACE VIEW vw_clients_changes AS
WITH snapshot_dates AS (
    SELECT
        snapshot_date,
        LAG(snapshot_date) OVER (
            ORDER BY snapshot_date
        ) AS previous_snapshot_date
    FROM (
        SELECT DISTINCT snapshot_date
        FROM clients_history
        WHERE is_observed_in_source = 1
    ) AS dates
)
SELECT
    d.snapshot_date,
    SUM(
        CASE
            WHEN ch2.id IS NULL THEN 1
            ELSE 0
        END
    ) AS new_clients,
    SUM(
        CASE
            WHEN ch2.id IS NOT NULL
             AND (
                NOT (ch1.age <=> ch2.age)
                OR NOT (ch1.job <=> ch2.job)
                OR NOT (ch1.marital <=> ch2.marital)
                OR NOT (ch1.education <=> ch2.education)
                OR NOT (ch1.balance <=> ch2.balance)
                OR NOT (ch1.`default` <=> ch2.`default`)
                OR NOT (ch1.housing <=> ch2.housing)
                OR NOT (ch1.loan <=> ch2.loan)
             )
            THEN 1
            ELSE 0
        END
    ) AS updated_clients
FROM snapshot_dates d
JOIN clients_history ch1
    ON ch1.snapshot_date = d.snapshot_date
    AND ch1.is_observed_in_source = 1
LEFT JOIN clients_history ch2
    ON ch2.id = ch1.id
    AND ch2.snapshot_date = d.previous_snapshot_date
    AND ch2.is_observed_in_source = 1
GROUP BY d.snapshot_date;


-- Check tha data
SELECT *
FROM vw_snapshot_kpi;


-- Check tha data
SELECT *
FROM vw_clients_changes;
