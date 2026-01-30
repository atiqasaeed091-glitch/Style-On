-- Test pg_net.http_post to verify it's working
-- Run this in Supabase SQL Editor

-- Simple test to call a public API
SELECT pg_net.http_post(
    url := 'https://httpbin.org/post',
    headers := '{"Content-Type": "application/json"}'::jsonb,
    body := '{"test": "hello"}'::jsonb
);

-- If this works, you should see a response with status 200
-- If it fails, pg_net might not have the right permissions
