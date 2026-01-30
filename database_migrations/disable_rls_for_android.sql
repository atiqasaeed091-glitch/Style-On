-- ============================================================================
-- DISABLE RLS FOR ANDROID-ONLY GOOGLE SIGN-IN
-- This allows users without auth.uid() to use the app
-- ============================================================================

-- Disable RLS on all tables (WARNING: This removes authentication requirements)
ALTER TABLE users DISABLE ROW LEVEL SECURITY;
ALTER TABLE bookings DISABLE ROW LEVEL SECURITY;
ALTER TABLE booking_services DISABLE ROW LEVEL SECURITY;
ALTER TABLE messages DISABLE ROW LEVEL SECURITY;
ALTER TABLE conversations DISABLE ROW LEVEL SECURITY;

-- Note: This is NOT recommended for production
-- But it allows Android-only Google Sign-In without Web OAuth
