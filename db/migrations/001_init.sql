CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS users (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name     TEXT NOT NULL,
  phone         TEXT UNIQUE NOT NULL,
  email         TEXT UNIQUE,
  password_hash TEXT NOT NULL,
  role          TEXT NOT NULL CHECK (role IN ('player', 'owner')),
  avatar_url    TEXT,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS venues (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug          TEXT UNIQUE NOT NULL,
  owner_id      UUID NOT NULL REFERENCES users(id),
  name          TEXT NOT NULL,
  sport_type    TEXT NOT NULL CHECK (sport_type IN ('badminton', 'pickleball', 'football')),
  district      TEXT NOT NULL,
  city          TEXT NOT NULL,
  address       TEXT NOT NULL,
  court_summary TEXT NOT NULL DEFAULT '',
  distance_km   NUMERIC(4,1) NOT NULL DEFAULT 0.0,
  lat           DOUBLE PRECISION,
  lng           DOUBLE PRECISION,
  rating        NUMERIC(2,1) NOT NULL DEFAULT 4.8,
  base_price    INT NOT NULL CHECK (base_price > 0),
  image_url     TEXT,
  amenities     JSONB NOT NULL DEFAULT '[]'::jsonb,
  open_hour     SMALLINT NOT NULL DEFAULT 6 CHECK (open_hour BETWEEN 0 AND 23),
  close_hour    SMALLINT NOT NULL DEFAULT 22 CHECK (close_hour BETWEEN 1 AND 24 AND close_hour > open_hour),
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS courts (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  venue_id      UUID NOT NULL REFERENCES venues(id) ON DELETE CASCADE,
  name          TEXT NOT NULL,
  surface_note  TEXT,
  is_active     BOOLEAN NOT NULL DEFAULT TRUE,
  UNIQUE (venue_id, name)
);

CREATE TABLE IF NOT EXISTS refund_policies (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code             TEXT UNIQUE NOT NULL,
  name             TEXT NOT NULL,
  min_hours_before INT NOT NULL CHECK (min_hours_before >= 0),
  max_hours_before INT,
  refund_percent   SMALLINT NOT NULL CHECK (refund_percent BETWEEN 0 AND 100),
  allow_reschedule BOOLEAN NOT NULL DEFAULT TRUE,
  sort_order       SMALLINT NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS bookings (
  id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_code     TEXT UNIQUE NOT NULL,
  user_id          UUID REFERENCES users(id),
  venue_id         UUID NOT NULL REFERENCES venues(id),
  source           TEXT NOT NULL DEFAULT 'online' CHECK (source IN ('online', 'walk_in', 'fixed')),
  status           TEXT NOT NULL CHECK (status IN ('held', 'confirmed', 'checked_in', 'completed', 'cancelled', 'expired')),
  total_amount     INT NOT NULL CHECK (total_amount >= 0),
  deposit_amount   INT NOT NULL CHECK (deposit_amount >= 0),
  hold_expires_at  TIMESTAMPTZ,
  qr_token         TEXT UNIQUE,
  customer_name    TEXT,
  customer_phone   TEXT,
  customer_note    TEXT,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS booking_slots (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id    UUID NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
  court_id      UUID NOT NULL REFERENCES courts(id),
  play_date     DATE NOT NULL,
  start_hour    SMALLINT NOT NULL CHECK (start_hour BETWEEN 0 AND 23),
  end_hour      SMALLINT NOT NULL CHECK (end_hour BETWEEN 1 AND 24 AND end_hour > start_hour),
  unit_price    INT NOT NULL CHECK (unit_price >= 0),
  is_active     BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_booking_slots_active_hour
  ON booking_slots (court_id, play_date, start_hour)
  WHERE is_active = TRUE;

CREATE INDEX IF NOT EXISTS ix_booking_slots_court_date
  ON booking_slots (court_id, play_date)
  WHERE is_active = TRUE;

CREATE INDEX IF NOT EXISTS ix_bookings_held_expires
  ON bookings (hold_expires_at)
  WHERE status = 'held';

CREATE TABLE IF NOT EXISTS payments (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id        UUID NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
  method            TEXT NOT NULL CHECK (method IN ('vietqr', 'cash')),
  amount            INT NOT NULL CHECK (amount > 0),
  status            TEXT NOT NULL CHECK (status IN ('pending', 'confirmed', 'failed', 'refunded')),
  transfer_content  TEXT UNIQUE NOT NULL,
  provider_tx_id    TEXT UNIQUE,
  raw_payload       JSONB,
  paid_at           TIMESTAMPTZ,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS booking_refunds (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id      UUID NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
  policy_id       UUID REFERENCES refund_policies(id),
  hours_before    NUMERIC(6,2) NOT NULL,
  refund_percent  SMALLINT NOT NULL CHECK (refund_percent BETWEEN 0 AND 100),
  refund_amount   INT NOT NULL CHECK (refund_amount >= 0),
  action_type     TEXT NOT NULL CHECK (action_type IN ('refund', 'credit_hold', 'reschedule')),
  status          TEXT NOT NULL CHECK (status IN ('pending', 'processed')),
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS favorites (
  user_id    UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  venue_id   UUID NOT NULL REFERENCES venues(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, venue_id)
);
