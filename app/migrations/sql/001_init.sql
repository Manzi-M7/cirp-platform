-- CIRP schema v1: PostGIS, incidents, reports, confirmations, status history
\set ON_ERROR_STOP on

CREATE EXTENSION IF NOT EXISTS postgis;

-- An incident groups nearby reports of the same kind (situational awareness)
CREATE TABLE IF NOT EXISTS incidents (
    id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    category          text NOT NULL CHECK (category IN ('crime','safety','infrastructure')),
    status            text NOT NULL DEFAULT 'open'
                      CHECK (status IN ('open','acknowledged','in_progress','resolved','hidden')),
    location          geography(Point, 4326) NOT NULL,
    report_count      integer NOT NULL DEFAULT 1,
    first_reported_at timestamptz NOT NULL DEFAULT now(),
    last_reported_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS incidents_location_gix ON incidents USING GIST (location);
CREATE INDEX IF NOT EXISTS incidents_category_time_idx ON incidents (category, last_reported_at);

-- Individual reports; only the Cognito user ID is stored, no names or emails (data minimisation)
CREATE TABLE IF NOT EXISTS reports (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_sub    text NOT NULL,
    incident_id uuid REFERENCES incidents(id),
    category    text NOT NULL CHECK (category IN ('crime','safety','infrastructure')),
    description text CHECK (char_length(description) <= 1000),
    location    geography(Point, 4326) NOT NULL,
    media_key   text,
    status      text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','grouped','rejected')),
    created_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS reports_location_gix ON reports USING GIST (location);
CREATE INDEX IF NOT EXISTS reports_created_idx ON reports (created_at);

-- One confirmation per user per incident (reduces misinformation)
CREATE TABLE IF NOT EXISTS confirmations (
    incident_id uuid NOT NULL REFERENCES incidents(id) ON DELETE CASCADE,
    user_sub    text NOT NULL,
    created_at  timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (incident_id, user_sub)
);

-- Every status change by a moderator or responder is recorded (accountability)
CREATE TABLE IF NOT EXISTS status_updates (
    id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    incident_id uuid NOT NULL REFERENCES incidents(id) ON DELETE CASCADE,
    updated_by  text NOT NULL,
    role        text NOT NULL CHECK (role IN ('moderator','responder')),
    old_status  text,
    new_status  text NOT NULL,
    note        text CHECK (char_length(note) <= 500),
    created_at  timestamptz NOT NULL DEFAULT now()
);

-- Evidence for the logs
SELECT postgis_full_version();
SELECT ssl, version FROM pg_stat_ssl WHERE pid = pg_backend_pid();
\dt
