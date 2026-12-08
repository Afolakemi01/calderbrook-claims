-- Performance:
SELECT event_type,
    event_time
FROM claim_events_archive
WHERE claim_id = 4242;

EXPLAIN ANALYZE SELECT event_type,
    event_time
FROM claim_events_archive
WHERE claim_id = 4242;
-- Scan type: Parallel Seq Scan, Execution Time: 22.702 ms

-- Creating an index for claim_id
CREATE INDEX idx_claim_events_archive_claim_id
    ON claim_events_archive(claim_id);

-- check:
EXPLAIN ANALYZE SELECT event_type,
    event_time
FROM claim_events_archive
WHERE claim_id = 4242;
-- Before index:
-- Scan type: Parallel Seq Scan
-- Execution time: 22.702 ms

-- Created an index on claim_id to improve lookup performance.

-- After index:
-- Scan type: Bitmap Heap Scan (using Bitmap Index Scan)
-- Execution time: 0.423 ms


