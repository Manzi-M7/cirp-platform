-- CIRP nightly data retention (ethics: data minimisation)
\set ON_ERROR_STOP on
SELECT now() AS retention_run_at;

-- 1. Rejected reports are kept 30 days (time to review appeals), then deleted
DELETE FROM reports WHERE status = 'rejected' AND created_at < now() - interval '30 days';

-- 2. Resolved or hidden incidents are kept 180 days (accountability history), then deleted with their reports
BEGIN;
CREATE TEMP TABLE expired_incidents AS
  SELECT id FROM incidents
  WHERE status IN ('resolved', 'hidden') AND last_reported_at < now() - interval '180 days';
DELETE FROM reports   WHERE incident_id IN (SELECT id FROM expired_incidents);
DELETE FROM incidents WHERE id          IN (SELECT id FROM expired_incidents);
COMMIT;

SELECT (SELECT count(*) FROM reports) AS reports_remaining, (SELECT count(*) FROM incidents) AS incidents_remaining;
