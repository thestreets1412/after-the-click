CREATE TABLE rolls (
  id TEXT NOT NULL PRIMARY KEY,
  state TEXT NOT NULL CHECK (state IN ('shooting','full','developing','ready','sealed','opened')),
  submitted_us INTEGER,
  ready_us INTEGER,
  CHECK ((state IN ('shooting','full') AND submitted_us IS NULL AND ready_us IS NULL)
    OR (state NOT IN ('shooting','full') AND submitted_us IS NOT NULL
      AND ready_us IS NOT NULL AND ready_us - submitted_us = 172800000000))
);
CREATE UNIQUE INDEX single_active_roll ON rolls ((1)) WHERE state IN ('shooting','full');

CREATE TABLE assets (
  id TEXT NOT NULL PRIMARY KEY,
  relative_path TEXT NOT NULL UNIQUE,
  size_bytes INTEGER NOT NULL CHECK (size_bytes > 0),
  digest TEXT NOT NULL CHECK (length(digest) = 64),
  kind TEXT NOT NULL CHECK (kind IN ('source','render'))
);
CREATE TABLE frames (
  id TEXT NOT NULL PRIMARY KEY,
  roll_id TEXT NOT NULL REFERENCES rolls(id),
  ordinal INTEGER NOT NULL CHECK (ordinal BETWEEN 1 AND 12),
  source_id TEXT UNIQUE REFERENCES assets(id),
  UNIQUE (roll_id, ordinal)
);
CREATE TABLE envelopes (
  roll_id TEXT NOT NULL PRIMARY KEY REFERENCES rolls(id),
  claimed_us INTEGER,
  opened_us INTEGER,
  CHECK (opened_us IS NULL OR claimed_us IS NOT NULL)
);
CREATE TABLE negatives (
  roll_id TEXT NOT NULL PRIMARY KEY REFERENCES envelopes(roll_id),
  slot INTEGER NOT NULL UNIQUE CHECK (slot > 0)
);
CREATE TABLE albums (
  id TEXT NOT NULL PRIMARY KEY,
  title TEXT NOT NULL,
  capacity INTEGER CHECK (capacity IS NULL OR capacity > 0)
);
CREATE TABLE operations (
  id TEXT NOT NULL PRIMARY KEY,
  kind TEXT NOT NULL,
  target TEXT NOT NULL,
  phase TEXT NOT NULL CHECK (phase IN ('pending','done','aborted')),
  manifest TEXT NOT NULL
);
CREATE TABLE prints (
  id TEXT NOT NULL PRIMARY KEY,
  frame_id TEXT NOT NULL REFERENCES frames(id),
  render_id TEXT NOT NULL REFERENCES assets(id),
  envelope_id TEXT REFERENCES envelopes(roll_id),
  album_id TEXT REFERENCES albums(id),
  note TEXT NOT NULL DEFAULT '',
  origin TEXT NOT NULL CHECK (origin IN ('initial','copy')),
  op_id TEXT NOT NULL REFERENCES operations(id),
  CHECK ((album_id IS NULL) != (envelope_id IS NULL)),
  UNIQUE (op_id,frame_id)
);
CREATE UNIQUE INDEX first_print ON prints (frame_id) WHERE origin = 'initial';
CREATE TABLE cleanup (
  asset_id TEXT NOT NULL PRIMARY KEY REFERENCES assets(id)
);
PRAGMA user_version=1;
