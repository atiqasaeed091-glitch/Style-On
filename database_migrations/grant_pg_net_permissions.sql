-- Grant necessary permissions for the trigger to use pg_net
-- Run this in Supabase SQL Editor BEFORE the trigger

-- Grant usage on pg_net schema to the function
GRANT USAGE ON SCHEMA pg_net TO postgres, anon, authenticated, service_role;

-- Grant execute on pg_net.http_post to the roles
GRANT EXECUTE ON FUNCTION pg_net.http_post TO postgres, anon, authenticated, service_role;

-- Now recreate the trigger with the updated function
-- (Copy the entire fcm_trigger.sql file and run it after this)
