ALTER TABLE users
  DROP CONSTRAINT IF EXISTS users_role_check;

ALTER TABLE users
  ADD CONSTRAINT users_role_check
  CHECK (role IN ('player', 'owner', 'admin'));

ALTER TABLE users
  ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT TRUE;

ALTER TABLE venues
  ADD COLUMN IF NOT EXISTS approval_status TEXT NOT NULL DEFAULT 'approved'
    CHECK (approval_status IN ('pending', 'approved', 'rejected')),
  ADD COLUMN IF NOT EXISTS peak_start_hour SMALLINT
    CHECK (peak_start_hour IS NULL OR peak_start_hour BETWEEN 0 AND 23),
  ADD COLUMN IF NOT EXISTS peak_price_per_hour INT
    CHECK (peak_price_per_hour IS NULL OR peak_price_per_hour > 0),
  ADD COLUMN IF NOT EXISTS bank_code TEXT,
  ADD COLUMN IF NOT EXISTS bank_account_no TEXT,
  ADD COLUMN IF NOT EXISTS bank_account_name TEXT;

UPDATE venues
SET approval_status = 'approved'
WHERE approval_status IS NULL;

CREATE TABLE IF NOT EXISTS payouts (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id          UUID NOT NULL REFERENCES users(id),
  venue_id          UUID NOT NULL REFERENCES venues(id),
  period_start      DATE NOT NULL,
  period_end        DATE NOT NULL,
  booking_count     INT NOT NULL DEFAULT 0,
  gross_deposit     INT NOT NULL DEFAULT 0,
  refund_amount     INT NOT NULL DEFAULT 0,
  commission_amount INT NOT NULL DEFAULT 0,
  net_payout        INT NOT NULL DEFAULT 0,
  status            TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'paid')),
  note              TEXT,
  paid_at           TIMESTAMPTZ,
  created_at        TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS ix_payouts_owner_created
  ON payouts (owner_id, created_at DESC);

ALTER TABLE bookings
  ADD COLUMN IF NOT EXISTS payout_id UUID REFERENCES payouts(id),
  ADD COLUMN IF NOT EXISTS commission_amount INT NOT NULL DEFAULT 0;

CREATE INDEX IF NOT EXISTS ix_bookings_payout_pending
  ON bookings (venue_id, status)
  WHERE payout_id IS NULL;

CREATE TABLE IF NOT EXISTS partner_requests (
  id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id             UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  venue_name          TEXT NOT NULL,
  sport_type          TEXT NOT NULL CHECK (sport_type IN ('badminton', 'pickleball', 'football')),
  district            TEXT NOT NULL,
  city                TEXT NOT NULL DEFAULT 'TP. Hồ Chí Minh',
  address             TEXT NOT NULL,
  base_price          INT NOT NULL CHECK (base_price > 0),
  peak_start_hour     SMALLINT CHECK (peak_start_hour IS NULL OR peak_start_hour BETWEEN 0 AND 23),
  peak_price_per_hour INT CHECK (peak_price_per_hour IS NULL OR peak_price_per_hour > 0),
  open_hour           SMALLINT NOT NULL DEFAULT 6 CHECK (open_hour BETWEEN 0 AND 23),
  close_hour          SMALLINT NOT NULL DEFAULT 22 CHECK (close_hour BETWEEN 1 AND 24 AND close_hour > open_hour),
  bank_code           TEXT NOT NULL DEFAULT '',
  bank_account_no     TEXT NOT NULL DEFAULT '',
  bank_account_name   TEXT NOT NULL DEFAULT '',
  status              TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  reject_reason       TEXT,
  reviewed_by         UUID REFERENCES users(id),
  reviewed_at         TIMESTAMPTZ,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS ix_partner_requests_status
  ON partner_requests (status, created_at DESC);

-- Demo Admin: 0900000000 / Admin@123
INSERT INTO users (id, full_name, phone, email, password_hash, role, avatar_url, is_active)
VALUES (
  '11111111-1111-1111-1111-111111111103',
  'Quản trị viên SportBooking',
  '0900000000',
  'admin@sportbooking.vn',
  encode(sha256('sportbooking_salt:Admin@123'::bytea), 'hex'),
  'admin',
  'assets/images/user_avatar.jpg',
  TRUE
)
ON CONFLICT (phone) DO NOTHING;
