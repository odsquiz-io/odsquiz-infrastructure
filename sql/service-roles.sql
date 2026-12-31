-- One login role per service, which owns its schema and reaches no other. Run with psql as postgres after
-- the migration that creates the schemas, and again after a new table or a password rotation.
-- Reads the passwords from AUTH_DB_PASSWORD, INITIATIVES_DB_PASSWORD, QUIZ_DB_PASSWORD and
-- ADMIN_DB_PASSWORD.
\set ON_ERROR_STOP on
\getenv auth_password AUTH_DB_PASSWORD
\getenv initiatives_password INITIATIVES_DB_PASSWORD
\getenv quiz_password QUIZ_DB_PASSWORD
\getenv admin_password ADMIN_DB_PASSWORD

BEGIN;

SELECT format('CREATE ROLE %I LOGIN', 'odsquiz_' || service)
FROM unnest(ARRAY['auth', 'initiatives', 'quiz', 'admin']) AS service
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'odsquiz_' || service)
\gexec

ALTER ROLE odsquiz_auth PASSWORD :'auth_password';
ALTER ROLE odsquiz_initiatives PASSWORD :'initiatives_password';
ALTER ROLE odsquiz_quiz PASSWORD :'quiz_password';
ALTER ROLE odsquiz_admin PASSWORD :'admin_password';

-- postgres is not a superuser on Cloud SQL: it needs the memberships to hand over and maintain the tables.
GRANT odsquiz_auth, odsquiz_initiatives, odsquiz_quiz, odsquiz_admin TO CURRENT_USER WITH INHERIT TRUE, SET TRUE;

SELECT format('ALTER ROLE %I IN DATABASE %I SET search_path = %I', 'odsquiz_' || service, current_database(), service)
FROM unnest(ARRAY['auth', 'initiatives', 'quiz', 'admin']) AS service
\gexec

SELECT format('ALTER SCHEMA %I OWNER TO %I', nspname, 'odsquiz_' || nspname)
FROM pg_namespace
WHERE nspname IN ('auth', 'initiatives', 'quiz', 'admin')
\gexec

SELECT format('ALTER TABLE %I.%I OWNER TO %I', schemaname, tablename, 'odsquiz_' || schemaname)
FROM pg_tables
WHERE schemaname IN ('auth', 'initiatives', 'quiz', 'admin')
\gexec

COMMIT;
