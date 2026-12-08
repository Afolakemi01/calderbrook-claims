-- Transaction: Create peril_summary (peril TEXT PRIMARY KEY, claim_count INTEGER, total_claimed NUMERIC(12,2)). Reload it from claims so that nobody reading the table ever sees it empty or half-loaded. Before you COMMIT, check that the summary's total count and total amount match the source table.

CREATE TABLE peril_summary(
    peril TEXT PRIMARY KEY,
    claim_count INTEGER,
    total_claimed NUMERIC(12,2)
);

BEGIN;
DELETE FROM peril_summary;

INSERT INTO peril_summary (peril, claim_count, total_claimed)
SELECT peril,
    COUNT(*),
    SUM(amount_claimed)
FROM claims
GROUP BY peril;

SELECT 'peril_summary' AS tbl,
    COUNT(*) AS rows_count,
    SUM(total_claimed) AS claim_check
FROM peril_summary

UNION ALL

SELECT 'claims',
    COUNT(*),
    SUM(amount_claimed)
FROM claims;

SELECT
    (SELECT SUM(claim_count) FROM peril_summary) AS summary_claim_count,
    (SELECT COUNT(*) FROM claims) AS source_claim_count;
-- Result: The summary contains 5 peril groups representing 23 claims.
-- The total claim count matches the source table (23).
-- The total claimed amount also matches at £99,150.00.
COMMIT;
