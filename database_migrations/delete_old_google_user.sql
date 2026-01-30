-- ============================================================================
-- DELETE OLD GOOGLE USER (with hashed UUID)
-- Run this to remove the old user created with email-based UUID
-- ============================================================================

-- Delete the old Google user
DELETE FROM users WHERE email = 'pubg90230@gmail.com';

-- Note: After running this, sign in with Google again
-- Supabase will create a new user with the proper auth UUID
