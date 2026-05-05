-- ============================================================
-- قرية الكفرات — Supabase Database Setup
-- شغّل هذا الكود كامل في Supabase → SQL Editor → Run
-- ============================================================

-- 1. جدول الوحدات (يشمل قرية الكفرات + عين النجم)
CREATE TABLE IF NOT EXISTS units (
  id          TEXT PRIMARY KEY,
  plan        TEXT NOT NULL DEFAULT 'kafarat',  -- 'kafarat' أو 'an'
  zone        TEXT,
  zone_label  TEXT,
  zone_color  TEXT,
  name        TEXT,
  type        TEXT,
  area        INTEGER DEFAULT 0,
  price       INTEGER DEFAULT 0,
  status      TEXT DEFAULT 'available',         -- available / reserved / sold
  reserved_by JSONB,
  reserved_at BIGINT,
  expires_at  BIGINT,
  ref_id      TEXT,
  notes       TEXT,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

-- 2. جدول الحجوزات
CREATE TABLE IF NOT EXISTS reservations (
  id          TEXT PRIMARY KEY,
  unit_id     TEXT,
  unit_name   TEXT,
  zone        TEXT,
  type        TEXT,
  area        INTEGER,
  price       INTEGER,
  name        TEXT,
  phone       TEXT,
  business    TEXT,
  notes       TEXT,
  reserved_at BIGINT,
  expires_at  BIGINT,
  status      TEXT DEFAULT 'active',
  plan        TEXT DEFAULT 'kafarat',
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- 3. جدول الإعدادات والبراندينج والمحتوى (key-value)
CREATE TABLE IF NOT EXISTS app_settings (
  key        TEXT PRIMARY KEY,
  value      JSONB NOT NULL DEFAULT 'null'::jsonb,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- تفعيل RLS (Row Level Security)
-- ============================================================
ALTER TABLE units         ENABLE ROW LEVEL SECURITY;
ALTER TABLE reservations  ENABLE ROW LEVEL SECURITY;
ALTER TABLE app_settings  ENABLE ROW LEVEL SECURITY;

-- السماح للـ anon بكل العمليات (للموقع العام)
DROP POLICY IF EXISTS "allow_all_units"        ON units;
DROP POLICY IF EXISTS "allow_all_reservations" ON reservations;
DROP POLICY IF EXISTS "allow_all_settings"     ON app_settings;

CREATE POLICY "allow_all_units"
  ON units FOR ALL TO anon
  USING (true) WITH CHECK (true);

CREATE POLICY "allow_all_reservations"
  ON reservations FOR ALL TO anon
  USING (true) WITH CHECK (true);

CREATE POLICY "allow_all_settings"
  ON app_settings FOR ALL TO anon
  USING (true) WITH CHECK (true);

-- ============================================================
-- القيم الافتراضية
-- ============================================================
INSERT INTO app_settings (key, value) VALUES
  ('settings', '{"defaultDuration": 48, "showPrice": true}'::jsonb),
  ('branding',  '{"projectLogo": "", "marketerLogo": ""}'::jsonb),
  ('content',   '{}'::jsonb)
ON CONFLICT (key) DO NOTHING;

-- تحقق من الجداول
SELECT 'units' AS tbl, COUNT(*) FROM units
UNION ALL
SELECT 'reservations', COUNT(*) FROM reservations
UNION ALL
SELECT 'app_settings', COUNT(*) FROM app_settings;
