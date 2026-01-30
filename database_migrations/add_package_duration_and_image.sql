-- Migration: Add duration and image_url to service_packages table
-- Date: 2025-11-23
-- Description: Add fields to store total duration and package image

-- Add duration_minutes column (total duration of all services in the package)
ALTER TABLE service_packages 
ADD COLUMN IF NOT EXISTS duration_minutes INTEGER DEFAULT 0;

-- Add image_url column (image from first service in the package)
ALTER TABLE service_packages 
ADD COLUMN IF NOT EXISTS image_url TEXT;

-- Add comment for documentation
COMMENT ON COLUMN service_packages.duration_minutes IS 'Total duration in minutes (sum of all services in package)';
COMMENT ON COLUMN service_packages.image_url IS 'Package image URL (typically from first service in package)';
