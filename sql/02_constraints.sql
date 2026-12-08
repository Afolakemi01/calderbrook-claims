-- C1: Add a primary key to all 4 tables.
ALTER TABLE assessors
ADD CONSTRAINT pk_assessor_id PRIMARY KEY (assessor_id);

ALTER TABLE claims
ADD CONSTRAINT pk_claim_id PRIMARY KEY (claim_id);

ALTER TABLE payments
ADD CONSTRAINT pk_payment_id PRIMARY KEY (payment_id);

ALTER TABLE policies
ADD CONSTRAINT pk_policy_id PRIMARY KEY (policy_id);

-- C2: Add these foreign keys: claims.policy_id, claims.assessor_id, payments.claim_id, and assessors.team_lead_id
ALTER TABLE claims
ADD CONSTRAINT fk_claims_policy_id
    FOREIGN KEY (policy_id) REFERENCES policies (policy_id),
ADD CONSTRAINT fk_claims_assessor_id
    FOREIGN KEY (assessor_id) REFERENCES assessors (assessor_id);

ALTER TABLE payments
ADD CONSTRAINT fk_payments_claim_id
    FOREIGN KEY (claim_id) REFERENCES claims (claim_id);

ALTER TABLE assessors
ADD CONSTRAINT fk_assessors_team_lead
    FOREIGN KEY (team_lead_id) REFERENCES assessors (assessor_id);

-- C3: Add these CHECK constraints: status must be one of the 3 real values; closed_date cannot be before claim_date; a payment amount must be above 0.
ALTER TABLE claims
ADD CONSTRAINT chk_claims_status
    CHECK (status IN ('Settled', 'Open', 'Declined'));

ALTER TABLE claims
ADD CONSTRAINT chk_dates
    CHECK (closed_date >= claim_date);

ALTER TABLE payments
ADD CONSTRAINT chk_payment_amount
    CHECK (amount > 0);

-- C4: Prove that one constraint works.
-- INSERT INTO claims (claim_id, policy_id, assessor_id, claim_date, peril, status, amount_claimed, closed_date)
-- VALUES (125, 'P1001', 2, '2026-10-02', 'Flood', 'Unknown', 8200.00, '2026-11-15');

-- Error:
-- ERROR:  new row for relation "claims" violates check constraint "chk_claims_status"
-- DETAIL:  Failing row contains (125, P1001, 2, 2026-10-02, Flood, Unknown, 8200.00, 2026-11-15).
