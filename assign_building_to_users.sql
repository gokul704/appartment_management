-- ============================================
-- Assign Building to Existing Users
-- Run this in your Supabase SQL Editor
-- ============================================

-- Option 1: Assign the first building to all users (except admins)
-- This will assign the first building alphabetically to all residents and guards
DO $$
DECLARE
  first_building_id UUID;
BEGIN
  -- Get the first building (alphabetically by name)
  SELECT id INTO first_building_id 
  FROM buildings 
  ORDER BY name ASC 
  LIMIT 1;
  
  IF first_building_id IS NOT NULL THEN
    -- Update all residents and guards that don't have a building_id
    UPDATE users 
    SET building_id = first_building_id,
        updated_at = NOW()
    WHERE building_id IS NULL 
      AND role IN ('resident', 'guard')
      AND is_active = true;
    
    RAISE NOTICE 'Assigned building % to all residents and guards', first_building_id;
  ELSE
    RAISE NOTICE 'No buildings found. Please run mock_buildings_data.sql first.';
  END IF;
END $$;

-- Option 2: Assign specific building to specific user by phone number
-- Uncomment and update the phone number and building name as needed:
/*
DO $$
DECLARE
  target_user_id UUID;
  target_building_id UUID;
BEGIN
  -- Get user by phone number
  SELECT id INTO target_user_id 
  FROM users 
  WHERE phone_number = '9704704112'  -- Update this phone number
  LIMIT 1;
  
  -- Get building by name
  SELECT id INTO target_building_id 
  FROM buildings 
  WHERE name = 'Sunset Apartments'  -- Update this building name
  LIMIT 1;
  
  IF target_user_id IS NOT NULL AND target_building_id IS NOT NULL THEN
    UPDATE users 
    SET building_id = target_building_id,
        updated_at = NOW()
    WHERE id = target_user_id;
    
    RAISE NOTICE 'Assigned building to user';
  ELSE
    RAISE NOTICE 'User or building not found';
  END IF;
END $$;
*/

-- Option 3: Assign buildings randomly to users (distributes users across buildings)
-- Uncomment to use:
/*
DO $$
DECLARE
  building_record RECORD;
  user_record RECORD;
  building_count INT;
  building_index INT := 0;
BEGIN
  -- Get count of buildings
  SELECT COUNT(*) INTO building_count FROM buildings;
  
  IF building_count = 0 THEN
    RAISE NOTICE 'No buildings found. Please run mock_buildings_data.sql first.';
    RETURN;
  END IF;
  
  -- Loop through users without building_id
  FOR user_record IN 
    SELECT id FROM users 
    WHERE building_id IS NULL 
      AND role IN ('resident', 'guard')
      AND is_active = true
    ORDER BY created_at
  LOOP
    -- Get building by index (round-robin assignment)
    SELECT id INTO building_record.id
    FROM (
      SELECT id, ROW_NUMBER() OVER (ORDER BY name) as rn
      FROM buildings
    ) ranked
    WHERE rn = (building_index % building_count) + 1;
    
    -- Update user with building
    UPDATE users 
    SET building_id = building_record.id,
        updated_at = NOW()
    WHERE id = user_record.id;
    
    building_index := building_index + 1;
  END LOOP;
  
  RAISE NOTICE 'Assigned buildings to % users', building_index;
END $$;
*/

-- Verify the assignments
SELECT 
  u.id,
  u.phone_number,
  u.name,
  u.role,
  u.apartment_number,
  b.name as building_name,
  b.address as building_address
FROM users u
LEFT JOIN buildings b ON u.building_id = b.id
WHERE u.role IN ('resident', 'guard')
ORDER BY u.role, b.name, u.apartment_number;

