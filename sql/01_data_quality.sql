--A1: Count the rows in each of the 4 main tables
SELECT 'assessors' AS table_name,
    COUNT(*) AS rows
FROM assessors

UNION ALL

SELECT 'claims',
    COUNT(*)
FROM claims

UNION ALL

SELECT 'payments',
    COUNT(*)
FROM payments

UNION ALL

SELECT 'policies',
    COUNT(*)
FROM policies;
-- Result: The assessors table contains 6 rows, claims contains 25 rows, payments contains 18 rows, and policies contains 14 rows.

-- A2: Show each distinct status and how many claims have it.
SELECT status,
    COUNT(*) AS status_claims
FROM claims
GROUP BY status;
-- Result: The status column contains inconsistent spelling, capitalisation and spacing, with multiple variations of the same status.

-- Fix:
UPDATE claims
SET status = INITCAP(TRIM(status));


-- Check:
SELECT status,
    COUNT(*) AS status_claims
FROM claims
GROUP BY status;
-- Result: All claim statuses have been successfully standardised to Open, Settled and Declined.

-- A3: Find the duplicate payments, then delete them.
SELECT claim_id,
    paid_date,
    amount,
    COUNT(*) AS claim_counts
FROM payments
GROUP BY claim_id, paid_date, amount
HAVING COUNT(*) > 1;
-- Result: Duplicate payments were found for claims 105 and 116, with each payment appearing twice.
-- Fix:
DELETE FROM payments
WHERE payment_id IN(
    SELECT payment_id
    FROM (SELECT payment_id,
            ROW_NUMBER() OVER(PARTITION BY claim_id, paid_date, amount ORDER BY payment_id) AS rn
        FROM payments
    ) AS duplicates
    WHERE rn > 1
);

-- check:
SELECT claim_id,
    paid_date,
    amount,
    COUNT(*) AS claim_counts
FROM payments
GROUP BY claim_id, paid_date, amount
HAVING COUNT(*) > 1;
-- All duplicate payments were deleted, keeping the earliest payment_id for each matching claim, date and amount.

-- A4: Find the claims that point to a missing policy, then delete them and anything that depends on them.
SELECT claim_id
FROM claims c
WHERE NOT EXISTS(
    SELECT 1
    FROM policies p
    WHERE c.policy_id = p.policy_id
);
-- Result: claim_id 124 and 125 points to a missing policy id.

-- Fix: First delete claim_id with no policy_id from payments
DELETE FROM payments
WHERE claim_id IN(
    SELECT claim_id
    FROM (
        SELECT p.claim_id
        FROM payments p
        JOIN claims c
        ON c.claim_id = p.claim_id
        WHERE NOT EXISTS(
            SELECT 1
            FROM policies po
            WHERE po.policy_id = c.policy_id
        )
    ) AS claim_check
);
-- Check:
SELECT *
FROM payments
WHERE claim_id IN (124, 125);
-- claim_id 124 has been removed

-- Deleting claim_id with no policy_id from claims
DELETE FROM claims
WHERE claim_id IN(
    SELECT claim_id
    FROM (
        SELECT c.claim_id
        FROM claims c
        WHERE NOT EXISTS(
            SELECT 1
            FROM policies p
            WHERE p.policy_id = c.policy_id
        )
    ) AS claim_checks
);

-- Check:
SELECT claim_id
FROM claims c
WHERE NOT EXISTS(
    SELECT 1
    FROM policies p
    WHERE c.policy_id = p.policy_id
);
-- claim_id 124 and claim_id 125 have both been deleted.


-- Recounting all rows
SELECT 'assessors' AS table_name,
    COUNT(*) AS rows
FROM assessors

UNION ALL

SELECT 'claims',
    COUNT(*)
FROM claims

UNION ALL

SELECT 'payments',
    COUNT(*)
FROM payments

UNION ALL

SELECT 'policies',
    COUNT(*)
FROM policies;
-- Result: After cleaning, the assessors table contains 6 rows, claims contains 23 rows, payments contains 15 rows, and policies contains 14 rows.
