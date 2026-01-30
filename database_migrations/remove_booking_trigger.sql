-- ============================================================================
-- REMOVE BOOKING NOTIFICATION TRIGGER
-- Run this in Supabase SQL Editor to remove the trigger that uses pg_net
-- We're using Supabase Database Webhooks instead
-- ============================================================================

-- Drop the trigger
DROP TRIGGER IF EXISTS trigger_notify_new_booking ON bookings;

-- Drop the function
DROP FUNCTION IF EXISTS notify_new_booking();

-- Verify removal
DO $$
DECLARE
  trigger_count INTEGER;
  function_count INTEGER;
BEGIN
  -- Check if trigger exists
  SELECT COUNT(*) INTO trigger_count
  FROM information_schema.triggers
  WHERE trigger_name = 'trigger_notify_new_booking';
  
  -- Check if function exists
  SELECT COUNT(*) INTO function_count
  FROM pg_proc
  WHERE proname = 'notify_new_booking';
  
  IF trigger_count = 0 THEN
    RAISE NOTICE '✅ Trigger removed successfully';
  ELSE
    RAISE NOTICE '⚠️  Trigger still exists';
  END IF;
  
  IF function_count = 0 THEN
    RAISE NOTICE '✅ Function removed successfully';
  ELSE
    RAISE NOTICE '⚠️  Function still exists';
  END IF;
  
  RAISE NOTICE '';
  RAISE NOTICE '========================================';
  RAISE NOTICE '✅ CLEANUP COMPLETE';
  RAISE NOTICE '========================================';
  RAISE NOTICE '';
  RAISE NOTICE 'Now configure the Supabase Database Webhook:';
  RAISE NOTICE '1. Go to: https://supabase.com/dashboard/project/qdsmsowxrbuclaekebna/database/webhooks';
  RAISE NOTICE '2. Create webhook for bookings table (INSERT event)';
  RAISE NOTICE '3. URL: https://qdsmsowxrbuclaekebna.supabase.co/functions/v1/send-fcm-notification';
  RAISE NOTICE '';
END $$;
