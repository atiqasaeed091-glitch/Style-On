-- ============================================================================
-- SUPABASE STORAGE BUCKET SETUP FOR IMAGES
-- Run these commands in your Supabase SQL Editor
-- ============================================================================

-- Check if 'images' bucket exists
SELECT * FROM storage.buckets WHERE name = 'images';

-- If the bucket doesn't exist, create it with the following command:
-- (Run this in Supabase Dashboard -> Storage, or via SQL)

INSERT INTO storage.buckets (id, name, public)
VALUES ('images', 'images', true)
ON CONFLICT (id) DO NOTHING;

-- Set up storage policies for the 'images' bucket
-- Allow authenticated users to upload images

-- Policy: Allow authenticated users to upload
CREATE POLICY "Allow authenticated uploads"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'images');

-- Policy: Allow authenticated users to update their own files
CREATE POLICY "Allow authenticated updates"
ON storage.objects
FOR UPDATE
TO authenticated
USING (bucket_id = 'images');

-- Policy: Allow public read access to images
CREATE POLICY "Allow public read access"
ON storage.objects
FOR SELECT
TO public
USING (bucket_id = 'images');

-- Policy: Allow authenticated users to delete their own files
CREATE POLICY "Allow authenticated deletes"
ON storage.objects
FOR DELETE
TO authenticated
USING (bucket_id = 'images');

-- ============================================================================
-- ALTERNATIVE: If you already have a bucket with a different name
-- ============================================================================

-- Option 1: Rename your existing bucket (if it exists)
-- UPDATE storage.buckets SET name = 'images' WHERE name = 'salon-images';

-- Option 2: Check what buckets you currently have
SELECT * FROM storage.buckets;

-- ============================================================================
-- VERIFY SETUP
-- ============================================================================

-- Check if bucket exists and is public
SELECT id, name, public, created_at
FROM storage.buckets
WHERE name = 'images';

-- Check policies
SELECT *
FROM pg_policies
WHERE tablename = 'objects'
AND schemaname = 'storage';
