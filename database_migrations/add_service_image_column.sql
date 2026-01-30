-- Add image_url column to services table
-- Run this in your Supabase SQL Editor

ALTER TABLE services ADD COLUMN IF NOT EXISTS image_url TEXT;

COMMENT ON COLUMN services.image_url IS 'URL to the service image stored in Supabase Storage';
