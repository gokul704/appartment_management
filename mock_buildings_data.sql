-- ============================================
-- Mock Buildings Data
-- Run this in your Supabase SQL Editor
-- ============================================

-- Option 1: Insert buildings without admin_id (simpler)
INSERT INTO buildings (id, name, address, city, state, pincode, total_apartments, admin_id, created_at, updated_at)
VALUES 
  (
    gen_random_uuid(),
    'Sunset Apartments',
    '123 Main Street',
    'Mumbai',
    'Maharashtra',
    '400001',
    50,
    NULL,
    NOW(),
    NOW()
  ),
  (
    gen_random_uuid(),
    'Green Valley Residency',
    '456 Park Avenue',
    'Delhi',
    'Delhi',
    '110001',
    100,
    NULL,
    NOW(),
    NOW()
  ),
  (
    gen_random_uuid(),
    'Ocean View Towers',
    '789 Beach Road',
    'Chennai',
    'Tamil Nadu',
    '600001',
    75,
    NULL,
    NOW(),
    NOW()
  ),
  (
    gen_random_uuid(),
    'Mountain Heights',
    '321 Hill Street',
    'Bangalore',
    'Karnataka',
    '560001',
    60,
    NULL,
    NOW(),
    NOW()
  ),
  (
    gen_random_uuid(),
    'Riverside Complex',
    '654 River Drive',
    'Pune',
    'Maharashtra',
    '411001',
    80,
    NULL,
    NOW(),
    NOW()
  )
ON CONFLICT (id) DO NOTHING;

-- Option 2: If you want to link buildings to admin user (Gokul - 9704704112)
-- First, get the admin user ID, then uncomment and update the admin_id below:
/*
-- Get admin user ID
DO $$
DECLARE
  admin_user_id UUID;
BEGIN
  SELECT id INTO admin_user_id 
  FROM users 
  WHERE phone_number = '9704704112' AND role = 'admin' 
  LIMIT 1;
  
  -- Update buildings with admin_id
  UPDATE buildings 
  SET admin_id = admin_user_id 
  WHERE admin_id IS NULL;
END $$;
*/

-- Verify the buildings were inserted
SELECT 
  id, 
  name, 
  address, 
  city, 
  state,
  pincode,
  total_apartments, 
  admin_id,
  created_at 
FROM buildings 
ORDER BY created_at DESC;

