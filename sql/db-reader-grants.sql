-- Read-only access for odsquiz-db-reader; password hashes stay hidden.
GRANT USAGE ON SCHEMA auth, initiatives, quiz, admin TO "odsquiz-db-reader@odsquiz-dev.iam";
GRANT SELECT ON ALL TABLES IN SCHEMA auth, initiatives, quiz, admin TO "odsquiz-db-reader@odsquiz-dev.iam";
REVOKE SELECT ON auth.users FROM "odsquiz-db-reader@odsquiz-dev.iam";
GRANT SELECT (id, name, email, created_at, updated_at, cep, city, state, role,
  suspended_at, suspension_reason, terms_version, terms_accepted_at)
  ON auth.users TO "odsquiz-db-reader@odsquiz-dev.iam";
