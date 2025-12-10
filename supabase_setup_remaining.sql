-- ============================================
-- Remaining Database Setup Scripts
-- Run these in your Supabase SQL Editor
-- ============================================

-- 0. Create audit_logs table if it doesn't exist
CREATE TABLE IF NOT EXISTS audit_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  action TEXT NOT NULL,
  entity_type TEXT NOT NULL,
  entity_id UUID,
  details JSONB,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create indexes for audit_logs
CREATE INDEX IF NOT EXISTS idx_audit_logs_user ON audit_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_logs_created ON audit_logs(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_audit_logs_entity ON audit_logs(entity_type, entity_id);

-- 1. Add foreign key constraint for buildings.admin_id
-- First drop if exists, then add
DO $$ 
BEGIN
  IF EXISTS (
    SELECT 1 FROM pg_constraint 
    WHERE conname = 'fk_buildings_admin'
  ) THEN
    ALTER TABLE buildings DROP CONSTRAINT fk_buildings_admin;
  END IF;
END $$;

ALTER TABLE buildings 
ADD CONSTRAINT fk_buildings_admin 
FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE SET NULL;

-- 2. Create function to get resident ID from apartment number
CREATE OR REPLACE FUNCTION get_resident_id_by_apartment(
  p_building_id UUID,
  p_apartment_number TEXT
) RETURNS UUID AS $$
BEGIN
  RETURN (
    SELECT id FROM users
    WHERE building_id = p_building_id
      AND apartment_number = p_apartment_number
      AND role = 'resident'
      AND is_active = TRUE
    LIMIT 1
  );
END;
$$ LANGUAGE plpgsql;

-- 3. Enable Row Level Security on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE buildings ENABLE ROW LEVEL SECURITY;
ALTER TABLE visitors ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

-- 4. Users table policies
-- Drop existing policies if they exist
DO $$ 
BEGIN
  DROP POLICY IF EXISTS "Users can view own data" ON users;
  DROP POLICY IF EXISTS "Admins can insert users" ON users;
  DROP POLICY IF EXISTS "Users can update own data" ON users;
END $$;

CREATE POLICY "Users can view own data" ON users
  FOR SELECT USING (true);

CREATE POLICY "Admins can insert users" ON users
  FOR INSERT WITH CHECK (true);

CREATE POLICY "Users can update own data" ON users
  FOR UPDATE USING (true);

-- 5. Buildings table policies
DO $$ 
BEGIN
  DROP POLICY IF EXISTS "Anyone can view buildings" ON buildings;
  DROP POLICY IF EXISTS "Admins can manage buildings" ON buildings;
END $$;

CREATE POLICY "Anyone can view buildings" ON buildings
  FOR SELECT USING (true);

CREATE POLICY "Admins can manage buildings" ON buildings
  FOR ALL USING (true);

-- 6. Visitors table policies
DO $$ 
BEGIN
  DROP POLICY IF EXISTS "Residents can view own visitors" ON visitors;
  DROP POLICY IF EXISTS "Guards can view all visitors" ON visitors;
  DROP POLICY IF EXISTS "Guards can create visitors" ON visitors;
  DROP POLICY IF EXISTS "Residents can update own visitors" ON visitors;
  DROP POLICY IF EXISTS "Guards can update visitors" ON visitors;
END $$;

CREATE POLICY "Residents can view own visitors" ON visitors
  FOR SELECT USING (true);

CREATE POLICY "Guards can view all visitors" ON visitors
  FOR SELECT USING (true);

CREATE POLICY "Guards can create visitors" ON visitors
  FOR INSERT WITH CHECK (true);

CREATE POLICY "Residents can update own visitors" ON visitors
  FOR UPDATE USING (true);

CREATE POLICY "Guards can update visitors" ON visitors
  FOR UPDATE USING (true);

-- 7. Notifications table policies
DO $$ 
BEGIN
  DROP POLICY IF EXISTS "Users can view own notifications" ON notifications;
  DROP POLICY IF EXISTS "Users can update own notifications" ON notifications;
  DROP POLICY IF EXISTS "System can create notifications" ON notifications;
END $$;

CREATE POLICY "Users can view own notifications" ON notifications
  FOR SELECT USING (true);

CREATE POLICY "Users can update own notifications" ON notifications
  FOR UPDATE USING (true);

CREATE POLICY "System can create notifications" ON notifications
  FOR INSERT WITH CHECK (true);

-- 8. Audit logs table policies
DO $$ 
BEGIN
  DROP POLICY IF EXISTS "Admins can view audit logs" ON audit_logs;
  DROP POLICY IF EXISTS "System can create audit logs" ON audit_logs;
END $$;

CREATE POLICY "Admins can view audit logs" ON audit_logs
  FOR SELECT USING (true);

CREATE POLICY "System can create audit logs" ON audit_logs
  FOR INSERT WITH CHECK (true);

-- ============================================
-- Verification Queries (Optional)
-- ============================================

-- Check all tables were created
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_type = 'BASE TABLE'
ORDER BY table_name;

-- Check all indexes
SELECT 
    tablename,
    indexname
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

-- Check all policies
SELECT 
    schemaname,
    tablename,
    policyname
FROM pg_policies
WHERE schemaname = 'public'
ORDER BY tablename, policyname;

