-- Create admin user: Gokul
-- Phone: 9704704112
-- Default Password: 704112 (last 6 digits)
-- SHA-256 Hash: e9a5d4a083b299adc463a66822710ea25c5a7aa8185e680ed41fc5cc21bbe71d

INSERT INTO users (
  phone_number, 
  name,
  role, 
  password_hash, 
  is_password_changed,
  is_active,
  created_at
) VALUES (
  '9704704112',
  'Gokul',
  'admin',
  'e9a5d4a083b299adc463a66822710ea25c5a7aa8185e680ed41fc5cc21bbe71d',  -- SHA-256 of '704112'
  false,
  true,
  NOW()
)
ON CONFLICT (phone_number) DO UPDATE
SET 
  name = 'Gokul',
  role = 'admin',
  password_hash = 'e9a5d4a083b299adc463a66822710ea25c5a7aa8185e680ed41fc5cc21bbe71d',
  is_password_changed = false,
  is_active = true,
  updated_at = NOW();

