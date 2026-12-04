-- After 091. No legacy tasks or audit logs are deleted or rewritten.
-- Legacy pending contracts finish through their original audit endpoint.
-- Publish a contract flow and grant approval:task:decide + contract:audit before new submissions.
ALTER TABLE contracts
 ADD COLUMN business_version INT NOT NULL DEFAULT 1,
 ADD COLUMN approval_engine VARCHAR(20) NOT NULL DEFAULT '';
