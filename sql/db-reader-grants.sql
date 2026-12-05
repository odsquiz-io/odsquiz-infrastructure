-- Read-only access for odsquiz-db-reader; password hashes and the quiz answers still waiting to be
-- anonymized stay hidden.
GRANT SELECT ON ALL TABLES IN SCHEMA public TO "odsquiz-db-reader@odsquiz-dev.iam";
REVOKE SELECT ON quiz_pending_responses FROM "odsquiz-db-reader@odsquiz-dev.iam";
REVOKE SELECT ON users FROM "odsquiz-db-reader@odsquiz-dev.iam";
GRANT SELECT (id, name, email, created_at, updated_at, cep, city, state, role,
  suspended_at, suspension_reason, terms_version, terms_accepted_at)
  ON users TO "odsquiz-db-reader@odsquiz-dev.iam";
