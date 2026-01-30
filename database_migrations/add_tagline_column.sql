-- Add tagline column to salons table
-- Run this in your Supabase SQL Editor

ALTER TABLE salons ADD COLUMN IF NOT EXISTS tagline TEXT;

COMMENT ON COLUMN salons.tagline IS 'Short catchy tagline for the salon (e.g., "Your beauty, our passion")';
