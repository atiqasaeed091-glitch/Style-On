-- ============================================================================
-- REMOVE FOREIGN KEY CONSTRAINT FOR GOOGLE SIGN-IN
-- This allows creating users without Supabase Auth
-- ============================================================================

-- Drop the foreign key constraint
ALTER TABLE users DROP CONSTRAINT IF EXISTS users_id_fkey;

-- Make id a regular UUID primary key (not referencing auth.users)
-- The column already exists, we just removed the foreign key

-- Now the users table can have users that don't exist in auth.users
-- This is necessary for Google Sign-In without Web OAuth

COMMENT ON TABLE users IS 'Users table - supports both Supabase Auth users and Google Sign-In users';
