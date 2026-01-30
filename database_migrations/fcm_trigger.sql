-- Database trigger to send FCM notifications when a new message is inserted
-- This calls the Supabase Edge Function to send push notifications

CREATE OR REPLACE FUNCTION notify_new_message()
RETURNS TRIGGER AS $$
DECLARE
  recipient_id UUID;
  recipient_fcm_token TEXT;
  sender_name TEXT;
  conversation_record RECORD;
  edge_function_url TEXT;
BEGIN
  -- Get conversation details
  SELECT * INTO conversation_record
  FROM conversations
  WHERE id = NEW.conversation_id;
  
  -- Determine recipient (the person who should receive the notification)
  IF NEW.sender_id = conversation_record.customer_id THEN
    -- Message from customer, notify salon owner
    recipient_id := conversation_record.salon_id;
  ELSE
    -- Message from salon, notify customer
    recipient_id := conversation_record.customer_id;
  END IF;
  
  -- Get recipient's FCM token
  SELECT fcm_token INTO recipient_fcm_token
  FROM users
  WHERE id = recipient_id;
  
  -- Get sender's name
  SELECT name INTO sender_name
  FROM users
  WHERE id = NEW.sender_id;
  
  -- If recipient has FCM token, send notification
  IF recipient_fcm_token IS NOT NULL THEN
    -- Set Edge Function URL
    edge_function_url := 'https://qdsmsowxrbuclaekebna.supabase.co/functions/v1/send-fcm-notification';
    
    -- Call Edge Function to send FCM notification using pg_net (in extensions schema)
    PERFORM extensions.http_post(
      url := edge_function_url,
      headers := '{"Content-Type": "application/json"}'::jsonb,
      body := jsonb_build_object(
        'fcmToken', recipient_fcm_token,
        'title', sender_name,
        'body', NEW.message_text,
        'conversationId', NEW.conversation_id
      )
    );
    
    RAISE NOTICE 'FCM notification sent to % for message: %', recipient_fcm_token, NEW.message_text;
  ELSE
    RAISE NOTICE 'No FCM token for user %, skipping notification', recipient_id;
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Drop existing trigger if it exists
DROP TRIGGER IF EXISTS trigger_notify_new_message ON messages;

-- Create trigger to send FCM notification on new message
CREATE TRIGGER trigger_notify_new_message
  AFTER INSERT ON messages
  FOR EACH ROW
  EXECUTE FUNCTION notify_new_message();

COMMENT ON FUNCTION notify_new_message() IS 'Sends FCM push notification when a new message is inserted';
