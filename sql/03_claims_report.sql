-- R1: For claims made in Q2 (1 April–30 June), show each peril with its number of claims and the total amount claimed. Only include perils with at least 3 claims.
SELECT peril,
    COUNT(*) AS claim_count,
    SUM(amount_claimed) AS total_claimed
FROM claims
WHERE claim_date BETWEEN '2026-04-01' AND '2026-06-30'
GROUP BY peril
HAVING COUNT(*) >= 3
ORDER BY total_claimed DESC;
-- Result: Flood had 3 claims totalling £16,900, Storm had 3 claims totalling £7,800, and Theft had 4 claims totalling £5,500.

-- R2: Every assessor, with their team lead's name and how many claims they have been assigned.
SELECT a.assessor_name,
    COALESCE(t.assessor_name, 'None') AS team_lead,
    COUNT(c.claim_id) AS claims_assigned
FROM assessors a
LEFT JOIN assessors t
ON a.team_lead_id = t.assessor_id
LEFT JOIN claims c
ON c.assessor_id = a.assessor_id
GROUP BY a.assessor_name, t.assessor_name
ORDER BY claims_assigned DESC, a.assessor_name;
-- Result: Tom Ashworth and Hannah Doyle have 7 claims each, Priya Nair has 5, Grace Mensah has 1, and Ewan Clarke and Leon Barker have 0.

-- R3: R3. Open claims that have no payments at all. Columns: claim_id, peril, days_open (as of 30 June 2026), age_band ('Over 60 days' / '31-60 days' / '0-30 days'), and assignment ('Unassigned' / 'Assigned'). Sort by days_open, highest first.
SELECT c.claim_id,
    c.peril,
    '2026-06-30' - c.claim_date AS days_open,
    CASE
        WHEN '2026-06-30' - c.claim_date > 60 THEN 'Over 60 days'
        WHEN '2026-06-30' - c.claim_date BETWEEN 31 AND 60 THEN '31-60 days'
        WHEN '2026-06-30' - c.claim_date >= 0 THEN '0-30 days'
        END AS age_band,
    CASE
        WHEN c.assessor_id IS NULL THEN 'Unassigned'
    ELSE 'Assigned'
    END AS assignment
FROM claims c
WHERE c.closed_date IS NULL
    AND NOT EXISTS(
    SELECT 1
    FROM payments p
    WHERE p.claim_id = c.claim_id
)
ORDER BY days_open DESC;
-- Result: 6 open claims have no payments. Three are unassigned and three are assigned. Their ages range from 0 to 125 days.

-- R4: Total paid out per month for payments made January–June 2026. Columns: month, total_paid, change_from_prev (the change from the previous month), running_total. Sort by month.
WITH monthly_payment AS(
    SELECT
        DATE_TRUNC('month', paid_date):: DATE AS month,
        SUM(amount) AS total_paid,
        LAG(DATE_TRUNC('month', paid_date):: DATE) OVER(ORDER BY DATE_TRUNC('month', paid_date)::DATE) AS prev_month

    FROM payments
    WHERE paid_date BETWEEN '2026-01-01' AND '2026-06-30'
    GROUP BY DATE_TRUNC('month', paid_date)),

calender_month AS (
    SELECT *
    FROM (
        VALUES
            ('2026-01-01':: DATE),
            ('2026-02-01':: DATE),
            ('2026-03-01':: DATE),
            ('2026-04-01'::DATE),
            ('2026-05-01':: DATE),
            ('2026-06-01':: DATE)

    ) AS generate_months(month)
)

SELECT m.month,

    COALESCE(mp.total_paid, 0) AS total_paid,

    COALESCE(mp.total_paid, 0)
     - LAG(COALESCE (mp.total_paid, 0))
     OVER(ORDER BY m.month) AS change_from_prev,

    SUM(COALESCE(mp.total_paid,0)) OVER(ORDER BY m.month) AS running_total

FROM calender_month m
LEFT JOIN monthly_payment mp
ON m.month = mp.month

ORDER BY m.month;
-- Result: Total payments were £0 in January, £11,100 in February, £7,000 in March, £8,600 in April, £20,200 in May and £10,900 in June. The cumulative payments from January to June totalled £57,800.

-- R5: For each cover type, the top 2 claims by amount claimed.
-- RANK keeps tied claims together and skips the next rank, so a tie never pulls in an extra claim.
WITH cover_ranking AS (
    SELECT p.cover_type,
        c.claim_id,
        c.amount_claimed,
        RANK() OVER(PARTITION BY p.cover_type ORDER BY c.amount_claimed DESC) AS claim_rank
    FROM policies p
    JOIN claims c
    ON p.policy_id = c.policy_id)
SELECT cover_type,
    claim_id,
    amount_claimed,
    claim_rank
FROM cover_ranking
WHERE claim_rank <= 2
ORDER BY cover_type, claim_rank;
-- Result: Buildings had 3 top-ranked claims, including a tie for second place at £6,800. Combined had 2 top claims, with the highest at £12,500. Contents had 2 top claims, with the highest at £7,400.

-- R6: Postcode districts that had a Flood claim in Q1 but no Flood claim in Q2.
SELECT SPLIT_PART(p.postcode, ' ', 1) AS postcode_district
FROM policies p
JOIN claims c
ON p.policy_id = c.policy_id
WHERE c.peril = 'Flood'
    AND c.claim_date BETWEEN '2026-01-01' AND '2026-03-31'

EXCEPT

SELECT SPLIT_PART(p.postcode, ' ', 1) AS postcode_district
FROM policies p
JOIN claims c
ON p.policy_id = c.policy_id
WHERE c.peril = 'Flood'
    AND c.claim_date BETWEEN '2026-04-01' AND '2026-06-30'
ORDER BY postcode_district;
-- Result: Three postcode districts (BL3, M14 and WN1) had Flood claims in Q1 but no Flood claims in Q2.
