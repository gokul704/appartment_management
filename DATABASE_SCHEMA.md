# Supabase Database Schema

This document outlines the database schema required for the Apartment Management System.

## Tables

### 1. users
Stores user information including residents, guards, and admins.

```sql
    CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    phone_number TEXT UNIQUE NOT NULL,
    name TEXT,
    role TEXT NOT NULL CHECK (role IN ('admin', 'resident', 'guard')),
    apartment_number TEXT,
    building_id UUID REFERENCES buildings(id),
    password_hash TEXT NOT NULL,
    is_password_changed BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    fcm_token TEXT,
    profile_image_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    last_login_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ DEFAULT NOW()
    );

    CREATE INDEX idx_users_phone ON users(phone_number);
    CREATE INDEX idx_users_building ON users(building_id);
    CREATE INDEX idx_users_role ON users(role);
```

### 2. buildings
Stores building information.

```sql
CREATE TABLE buildings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  address TEXT NOT NULL,
  city TEXT,
  state TEXT,
  pincode TEXT,
  total_apartments INTEGER NOT NULL,
  admin_id UUID REFERENCES users(id),
  settings JSONB,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);
```

### 3. visitors
Stores visitor information and tracking.

```sql
CREATE TABLE visitors (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  building_id UUID NOT NULL REFERENCES buildings(id),
  apartment_number TEXT NOT NULL,
  resident_id UUID NOT NULL REFERENCES users(id),
  guard_id UUID REFERENCES users(id),
  visitor_name TEXT NOT NULL,
  visitor_phone TEXT,
  visitor_email TEXT,
  purpose TEXT,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'checked_in', 'checked_out', 'expired')),
  visit_date TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  expected_arrival_time TIMESTAMPTZ,
  check_in_time TIMESTAMPTZ,
  check_out_time TIMESTAMPTZ,
  qr_code TEXT,
  otp TEXT,
  qr_code_expiry TIMESTAMPTZ,
  otp_expiry TIMESTAMPTZ,
  photo_url TEXT,
  vehicle_number TEXT,
  vehicle_type TEXT,
  is_frequent_visitor BOOLEAN DEFAULT FALSE,
  notes TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_visitors_resident ON visitors(resident_id);
CREATE INDEX idx_visitors_building ON visitors(building_id);
CREATE INDEX idx_visitors_status ON visitors(status);
CREATE INDEX idx_visitors_visit_date ON visitors(visit_date);
CREATE INDEX idx_visitors_qr_code ON visitors(qr_code);
CREATE INDEX idx_visitors_otp ON visitors(otp);
```

### 4. notifications
Stores push notifications for users.

```sql
CREATE TABLE notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES users(id),
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  type TEXT NOT NULL,
  data JSONB,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_notifications_read ON notifications(is_read);
```

### 5. audit_logs (Optional - for audit trail)
Stores audit trail of all activities.

```sql
CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id),
  action TEXT NOT NULL,
  entity_type TEXT NOT NULL,
  entity_id UUID,
  details JSONB,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_audit_logs_user ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_created ON audit_logs(created_at);
```

## Row Level Security (RLS) Policies

Enable RLS on all tables and create appropriate policies based on user roles.

### Example RLS Policies for users table:

```sql
-- Enable RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Admins can see all users
CREATE POLICY "Admins can view all users" ON users
  FOR SELECT USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Users can view their own data
CREATE POLICY "Users can view own data" ON users
  FOR SELECT USING (id = auth.uid());

-- Admins can insert users
CREATE POLICY "Admins can insert users" ON users
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid() AND role = 'admin'
    )
  );
```

Similar policies should be created for other tables based on your security requirements.

## Functions

### Function to get resident ID from apartment number:

```sql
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
    LIMIT 1
  );
END;
$$ LANGUAGE plpgsql;
```

