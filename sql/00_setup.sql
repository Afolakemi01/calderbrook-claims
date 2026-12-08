-- Calderbrook Insurance: home insurance claims extract, January to June 2026
-- Raw export from the claims system, loaded as-is (no keys, no constraints).
-- Run with: psql -d calderbrook_claims -f sql/00_setup.sql

DROP TABLE IF EXISTS claim_events_archive;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS claims;
DROP TABLE IF EXISTS policies;
DROP TABLE IF EXISTS assessors;

CREATE TABLE assessors (
    assessor_id    INTEGER,
    assessor_name  TEXT,
    team_lead_id   INTEGER
);

CREATE TABLE policies (
    policy_id       TEXT,
    customer_name   TEXT,
    postcode        TEXT,
    cover_type      TEXT,
    start_date      DATE,
    annual_premium  NUMERIC(10, 2)
);

CREATE TABLE claims (
    claim_id        INTEGER,
    policy_id       TEXT,
    assessor_id     INTEGER,
    claim_date      DATE,
    peril           TEXT,
    status          TEXT,
    amount_claimed  NUMERIC(10, 2),
    closed_date     DATE
);

CREATE TABLE payments (
    payment_id  INTEGER,
    claim_id    INTEGER,
    paid_date   DATE,
    amount      NUMERIC(10, 2)
);

INSERT INTO assessors VALUES
(1, 'Grace Mensah',  NULL),
(2, 'Tom Ashworth',  1),
(3, 'Priya Nair',    1),
(4, 'Ewan Clarke',   NULL),
(5, 'Hannah Doyle',  4),
(6, 'Leon Barker',   4);

INSERT INTO policies VALUES
('P1001', 'Amara Okonkwo',   'M14 5RT', 'Buildings', '2024-03-01', 420.00),
('P1002', 'Ben Hollis',      'M20 2LP', 'Contents',  '2025-01-15', 180.00),
('P1003', 'Chloe Barnes',    'OL1 3HQ', 'Combined',  '2023-06-10', 610.00),
('P1004', 'David Iqbal',     'BL3 6TA', 'Buildings', '2025-09-01', 395.00),
('P1005', 'Erin Walsh',      'SK4 1AB', 'Contents',  '2024-11-20', 165.00),
('P1006', 'Farah Siddiqui',  'M14 7QE', 'Combined',  '2025-04-05', 575.00),
('P1007', 'George Platt',    'OL1 4ZZ', 'Buildings', '2022-08-12', 440.00),
('P1008', 'Hana Kowalski',   'M20 6WD', 'Contents',  '2025-12-01', 190.00),
('P1009', 'Isaac Mwangi',    'BL3 2PP', 'Combined',  '2024-02-14', 630.00),
('P1010', 'Jade Thornton',   'SK4 9XY', 'Buildings', '2023-10-30', 410.00),
('P1011', 'Kofi Asante',     'WN1 1AA', 'Contents',  '2025-07-07', 175.00),
('P1012', 'Lucy Fenwick',    'M14 2BB', 'Combined',  '2024-05-19', 590.00),
('P1013', 'Mohammed Rahman', 'OL1 8CC', 'Buildings', '2025-02-28', 430.00),
('P1014', 'Nia Roberts',     'WN1 5DD', 'Contents',  '2024-09-09', 185.00);

INSERT INTO claims VALUES
(101, 'P1001', 2,    '2026-01-08', 'Flood',           'Settled',   8200.00, '2026-02-20'),
(102, 'P1004', 3,    '2026-01-15', 'Flood',           'settled',   6800.00, '2026-03-02'),
(103, 'P1003', 2,    '2026-01-22', 'Flood',           ' Settled',  3100.00, '2026-02-28'),
(104, 'P1002', 5,    '2026-02-03', 'Theft',           'Declined',   950.00, '2026-02-17'),
(105, 'P1005', 5,    '2026-02-11', 'Storm',           'Settled',   2300.00, '2026-03-20'),
(106, 'P1006', 3,    '2026-02-19', 'Escape of water', 'SETTLED',   6100.00, '2026-04-10'),
(107, 'P1008', NULL, '2026-02-25', 'Theft',           'Open',      1800.00, NULL),
(108, 'P1011', 2,    '2026-03-31', 'Flood',           'Open',      7400.00, NULL),
(109, 'P1009', 3,    '2026-03-12', 'Fire',            'Settled',  12500.00, '2026-05-05'),
(110, 'P1007', 5,    '2026-03-18', 'Storm',           'open ',     1600.00, NULL),
(111, 'P1010', 5,    '2026-04-02', 'Flood',           'Settled',   4200.00, '2026-05-14'),
(112, 'P1013', 2,    '2026-04-09', 'Flood',           'Open',      6800.00, NULL),
(113, 'P1008', NULL, '2026-06-30', 'Flood',           'Open',      5900.00, NULL),
(114, 'P1002', 5,    '2026-04-14', 'Theft',           'Settled',   1200.00, '2026-05-02'),
(115, 'P1005', 2,    '2026-04-20', 'Theft',           'declined',   700.00, '2026-05-01'),
(116, 'P1014', 1,    '2026-05-06', 'Theft',           'Settled',   2100.00, '2026-06-01'),
(117, 'P1011', NULL, '2026-06-12', 'Theft',           'Open',      1500.00, NULL),
(118, 'P1001', 5,    '2026-04-25', 'Storm',           'Settled',   3300.00, '2026-06-10'),
(119, 'P1009', 3,    '2026-05-17', 'Storm',           'OPEN',      2600.00, NULL),
(120, 'P1004', 2,    '2026-06-03', 'Storm',           'Declined',  1900.00, '2026-06-20'),
(121, 'P1003', 5,    '2026-05-22', 'Fire',            'Open',      9800.00, NULL),
(122, 'P1012', 3,    '2026-04-28', 'Escape of water', 'Settled ',  4500.00, '2026-06-15'),
(123, 'P1006', 2,    '2026-06-08', 'Escape of water', 'Open',      3900.00, NULL),
(124, 'P9001', 2,    '2026-03-05', 'Flood',           'Settled',   4000.00, '2026-04-01'),
(125, 'P9002', NULL, '2026-05-10', 'Theft',           'Open',      1100.00, NULL);

INSERT INTO payments VALUES
(1,  101, '2026-02-20',  8000.00),
(2,  102, '2026-03-02',  5000.00),
(3,  103, '2026-02-28',  3100.00),
(4,  105, '2026-03-20',  2000.00),
(5,  105, '2026-03-20',  2000.00),
(6,  106, '2026-04-10',  6100.00),
(7,  108, '2026-04-15',  2500.00),
(8,  109, '2026-05-05', 12000.00),
(9,  111, '2026-05-14',  4000.00),
(10, 112, '2026-05-20',  3000.00),
(11, 114, '2026-05-02',  1200.00),
(12, 116, '2026-06-01',  2100.00),
(13, 118, '2026-06-10',  3300.00),
(14, 119, '2026-06-18',  1000.00),
(15, 122, '2026-06-15',  4500.00),
(16, 116, '2026-06-01',  2100.00),
(17, 124, '2026-04-01',  4000.00),
(18, 108, '2026-07-02',  2000.00);

-- Archive of claim events from the old claims system (about 600,000 rows).
-- Kept for audit lookups. It is not linked to the tables above.
CREATE TABLE claim_events_archive (
    event_id    INTEGER,
    claim_id    INTEGER,
    event_type  TEXT,
    event_time  TIMESTAMP
);

INSERT INTO claim_events_archive
SELECT
    n,
    (n % 60000) + 1,
    (ARRAY['Logged', 'Assigned', 'Inspected', 'Paid', 'Closed'])[(n % 5) + 1],
    TIMESTAMP '2019-01-01 09:00' + (n * INTERVAL '7 minutes')
FROM generate_series(1, 600000) AS n;

ANALYZE;
