-- Test if the database trigger is working
-- Run this in Supabase SQL Editor to see if the trigger fires

-- First, check if the trigger exists
SELECT 
    trigger_name,
    event_manipulation,
    event_object_table,
    action_statement
FROM information_schema.triggers
WHERE trigger_name = 'trigger_notify_new_message';

-- Check if pg_net extension is enabled
SELECT * FROM pg_extension WHERE extname = 'pg_net';

-- Check recent messages to see if trigger should have fired
SELECT 
    id,
    conversation_id,
    sender_id,
    message_text,
    created_at
FROM messages
ORDER BY created_at DESC
LIMIT 5;

-- Check if users have FCM tokens
SELECT 
    id,
    name,
    fcm_token IS NOT NULL as has_fcm_token,
    LEFT(fcm_token, 50) as token_preview
FROM users
WHERE fcm_token IS NOT NULL;
