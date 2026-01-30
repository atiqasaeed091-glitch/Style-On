-- ============================================================================
-- RE-ENABLE RLS (Row Level Security)
-- Now that Google users are authenticated, we can enable RLS again
-- ============================================================================

-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE booking_services ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;

-- Note: The existing RLS policies from database_schema.sql will now work
-- because Google users have auth.uid() from Supabase Auth
