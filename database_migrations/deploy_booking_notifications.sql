-- ============================================================================
-- DEPLOY BOOKING NOTIFICATIONS
-- Run this entire file in Supabase SQL Editor to set up booking notifications
-- ============================================================================

-- This script will:
-- 1. Ensure pg_net permissions are granted
-- 2. Create the booking notification trigger
-- 3. Verify the setup

-- ============================================================================
-- STEP 1: Ensure pg_net permissions (if not already granted)
-- ============================================================================

DO $$
BEGIN
    -- Grant usage on pg_net schema
    GRANT USAGE ON SCHEMA pg_net TO postgres, anon, authenticated, service_role;
    
    -- Grant execute on pg_net.http_post
    GRANT EXECUTE ON FUNCTION pg_net.http_post TO postgres, anon, authenticated, service_role;
    
    RAISE NOTICE '✅ pg_net permissions granted';
EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE '⚠️  pg_net permissions may already be granted: %', SQLERRM;
END $$;

-- ============================================================================
-- STEP 2: Create booking notification function
-- ============================================================================

CREATE OR REPLACE FUNCTION notify_new_booking()
RETURNS TRIGGER AS $$
DECLARE
  salon_owner_id UUID;
  owner_fcm_token TEXT;
  customer_name TEXT;
  salon_name TEXT;
  edge_function_url TEXT;
  booking_time_formatted TEXT;
  booking_date_formatted TEXT;
BEGIN
  -- Get salon owner's user ID
  SELECT owner_id INTO salon_owner_id
  FROM salons
  WHERE id = NEW.salon_id;
  
  IF salon_owner_id IS NULL THEN
    RAISE NOTICE 'Salon not found for booking: %', NEW.id;
    RETURN NEW;
  END IF;
  
  -- Get salon owner's FCM token
  SELECT fcm_token INTO owner_fcm_token
  FROM users
  WHERE id = salon_owner_id;
  
  -- Get customer's name
  SELECT name INTO customer_name
  FROM users
  WHERE id = NEW.customer_id;
  
  -- Get salon name
  SELECT name INTO salon_name
  FROM salons
  WHERE id = NEW.salon_id;
  
  -- Format booking date and time for notification
  booking_date_formatted := TO_CHAR(NEW.booking_date, 'DD Mon YYYY');
  booking_time_formatted := NEW.booking_time::TEXT;
  
  -- If salon owner has FCM token, send notification
  IF owner_fcm_token IS NOT NULL THEN
    -- Set Edge Function URL
    edge_function_url := 'https://qdsmsowxrbuclaekebna.supabase.co/functions/v1/send-fcm-notification';
    
    -- Call Edge Function to send FCM notification using pg_net
    PERFORM extensions.http_post(
      url := edge_function_url,
      headers := '{"Content-Type": "application/json"}'::jsonb,
      body := jsonb_build_object(
        'type', 'booking',
        'fcmToken', owner_fcm_token,
        'title', 'New Booking Received! 🎉',
        'body', customer_name || ' booked for ' || booking_date_formatted || ' at ' || booking_time_formatted,
        'bookingId', NEW.id,
        'customerId', NEW.customer_id,
        'customerName', customer_name,
        'salonId', NEW.salon_id,
        'salonName', salon_name,
        'bookingDate', booking_date_formatted,
        'bookingTime', booking_time_formatted,
        'serviceType', NEW.service_type,
        'totalAmount', NEW.total_amount
      )
    );
    
    RAISE NOTICE '✅ Booking notification sent to salon owner % for booking: %', salon_owner_id, NEW.id;
  ELSE
    RAISE NOTICE '⚠️  No FCM token for salon owner %, skipping notification', salon_owner_id;
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

COMMENT ON FUNCTION notify_new_booking() IS 'Sends FCM push notification to salon owner when a new booking is created';

DO $$
BEGIN
  RAISE NOTICE '✅ Function notify_new_booking() created';
END $$;

-- ============================================================================
-- STEP 3: Create trigger
-- ============================================================================

-- Drop existing trigger if it exists
DROP TRIGGER IF EXISTS trigger_notify_new_booking ON bookings;

-- Create trigger to send FCM notification on new booking
CREATE TRIGGER trigger_notify_new_booking
  AFTER INSERT ON bookings
  FOR EACH ROW
  EXECUTE FUNCTION notify_new_booking();

DO $$
BEGIN
  RAISE NOTICE '✅ Trigger trigger_notify_new_booking created';
END $$;

-- ============================================================================
-- STEP 4: Verify setup
-- ============================================================================

-- Check if trigger exists
DO $$
DECLARE
  trigger_count INTEGER;
BEGIN
  SELECT COUNT(*) INTO trigger_count
  FROM information_schema.triggers
  WHERE trigger_name = 'trigger_notify_new_booking';
  
  IF trigger_count > 0 THEN
    RAISE NOTICE '✅ Trigger verification: trigger_notify_new_booking is installed';
  ELSE
    RAISE NOTICE '❌ Trigger verification: trigger_notify_new_booking NOT found';
  END IF;
END $$;

-- Check if function exists
DO $$
DECLARE
  function_count INTEGER;
BEGIN
  SELECT COUNT(*) INTO function_count
  FROM pg_proc
  WHERE proname = 'notify_new_booking';
  
  IF function_count > 0 THEN
    RAISE NOTICE '✅ Function verification: notify_new_booking() exists';
  ELSE
    RAISE NOTICE '❌ Function verification: notify_new_booking() NOT found';
  END IF;
END $$;

-- ============================================================================
-- SETUP COMPLETE!
-- ============================================================================

DO $$
BEGIN
  RAISE NOTICE '';
  RAISE NOTICE '========================================';
  RAISE NOTICE '✅ BOOKING NOTIFICATIONS SETUP COMPLETE';
  RAISE NOTICE '========================================';
  RAISE NOTICE '';
  RAISE NOTICE 'Next steps:';
  RAISE NOTICE '1. Deploy the updated Edge Function:';
  RAISE NOTICE '   supabase functions deploy send-fcm-notification';
  RAISE NOTICE '';
  RAISE NOTICE '2. Restart your Flutter app to load the new FCM service code';
  RAISE NOTICE '';
  RAISE NOTICE '3. Test by creating a booking as a customer';
  RAISE NOTICE '';
  RAISE NOTICE 'The salon owner should receive a notification:';
  RAISE NOTICE '"New Booking Received! 🎉"';
  RAISE NOTICE '';
END $$;
