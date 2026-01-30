-- ============================================================================
-- FAVORITES TABLE - QUICK REFERENCE & TEST QUERIES
-- ============================================================================

-- 1. CHECK IF TABLE EXISTS
-- ----------------------------------------------------------------------------
SELECT EXISTS (
  SELECT FROM information_schema.tables 
  WHERE table_schema = 'public' 
  AND table_name = 'favorites'
);


-- 2. VIEW TABLE STRUCTURE
-- ----------------------------------------------------------------------------
SELECT 
  column_name, 
  data_type, 
  is_nullable, 
  column_default
FROM information_schema.columns
WHERE table_name = 'favorites'
ORDER BY ordinal_position;


-- 3. CHECK INDEXES
-- ----------------------------------------------------------------------------
SELECT 
  indexname, 
  indexdef
FROM pg_indexes
WHERE tablename = 'favorites';


-- 4. CHECK RLS POLICIES
-- ----------------------------------------------------------------------------
SELECT 
  schemaname,
  tablename,
  policyname,
  permissive,
  roles,
  cmd,
  qual,
  with_check
FROM pg_policies
WHERE tablename = 'favorites';


-- 5. ADD A FAVORITE (Example - Replace UUIDs with actual values)
-- ----------------------------------------------------------------------------
-- INSERT INTO favorites (user_id, salon_id)
-- VALUES (
--   'your-user-uuid-here',
--   'salon-uuid-here'
-- );


-- 6. REMOVE A FAVORITE (Example)
-- ----------------------------------------------------------------------------
-- DELETE FROM favorites
-- WHERE user_id = 'your-user-uuid-here'
-- AND salon_id = 'salon-uuid-here';


-- 7. GET ALL FAVORITES FOR A USER (Example)
-- ----------------------------------------------------------------------------
-- SELECT * FROM user_favorite_salons
-- WHERE user_id = 'your-user-uuid-here'
-- ORDER BY favorited_at DESC;


-- 8. CHECK IF A SALON IS FAVORITED (Example)
-- ----------------------------------------------------------------------------
-- SELECT is_salon_favorited(
--   'your-user-uuid-here',
--   'salon-uuid-here'
-- );


-- 9. COUNT USER'S TOTAL FAVORITES (Example)
-- ----------------------------------------------------------------------------
-- SELECT get_user_favorites_count('your-user-uuid-here');


-- 10. COUNT HOW MANY USERS FAVORITED A SALON (Example)
-- ----------------------------------------------------------------------------
-- SELECT get_salon_favorites_count('salon-uuid-here');


-- 11. GET TOP FAVORITED SALONS
-- ----------------------------------------------------------------------------
SELECT 
  s.id,
  s.name,
  s.city,
  s.average_rating,
  COUNT(f.user_id) as favorites_count
FROM salons s
LEFT JOIN favorites f ON s.id = f.salon_id
WHERE s.is_active = true
GROUP BY s.id, s.name, s.city, s.average_rating
ORDER BY favorites_count DESC, s.average_rating DESC
LIMIT 10;


-- 12. GET RECENTLY FAVORITED SALONS (ALL USERS)
-- ----------------------------------------------------------------------------
SELECT 
  f.created_at,
  u.name as user_name,
  s.name as salon_name,
  s.city
FROM favorites f
JOIN users u ON f.user_id = u.id
JOIN salons s ON f.salon_id = s.id
ORDER BY f.created_at DESC
LIMIT 20;


-- 13. GET SALONS WITH MOST FAVORITES IN A CITY (Example city: 'Karachi')
-- ----------------------------------------------------------------------------
-- SELECT 
--   s.name,
--   s.address,
--   s.average_rating,
--   COUNT(f.user_id) as favorites_count
-- FROM salons s
-- LEFT JOIN favorites f ON s.id = f.salon_id
-- WHERE s.city = 'Karachi' AND s.is_active = true
-- GROUP BY s.id, s.name, s.address, s.average_rating
-- ORDER BY favorites_count DESC
-- LIMIT 5;


-- 14. VERIFY HELPER FUNCTIONS EXIST
-- ----------------------------------------------------------------------------
SELECT 
  routine_name,
  routine_type,
  data_type
FROM information_schema.routines
WHERE routine_schema = 'public'
AND routine_name LIKE '%favorite%'
OR routine_name LIKE '%salon%';


-- 15. TEST DATA INTEGRITY (Check foreign keys work)
-- ----------------------------------------------------------------------------
SELECT 
  tc.constraint_name,
  tc.table_name,
  kcu.column_name,
  ccu.table_name AS foreign_table_name,
  ccu.column_name AS foreign_column_name
FROM information_schema.table_constraints AS tc
JOIN information_schema.key_column_usage AS kcu
  ON tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage AS ccu
  ON ccu.constraint_name = tc.constraint_name
WHERE tc.table_name = 'favorites'
AND tc.constraint_type = 'FOREIGN KEY';


-- ============================================================================
-- CLEANUP COMMANDS (USE WITH CAUTION!)
-- ============================================================================

-- Remove all favorites for a user (Example)
-- ----------------------------------------------------------------------------
-- DELETE FROM favorites
-- WHERE user_id = 'your-user-uuid-here';


-- Remove all favorites for a salon (Example)
-- ----------------------------------------------------------------------------
-- DELETE FROM favorites
-- WHERE salon_id = 'salon-uuid-here';


-- View count before cleanup
-- ----------------------------------------------------------------------------
-- SELECT COUNT(*) as total_favorites FROM favorites;


-- ============================================================================
-- PERFORMANCE QUERIES
-- ============================================================================

-- Check table size
-- ----------------------------------------------------------------------------
SELECT 
  pg_size_pretty(pg_total_relation_size('favorites')) as total_size,
  pg_size_pretty(pg_relation_size('favorites')) as table_size,
  pg_size_pretty(pg_indexes_size('favorites')) as indexes_size;


-- Check query performance on large dataset
-- ----------------------------------------------------------------------------
EXPLAIN ANALYZE
SELECT * FROM user_favorite_salons
WHERE user_id = 'sample-user-uuid'
ORDER BY favorited_at DESC;
