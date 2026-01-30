-- Fix RLS policy to allow salon owners to read customer details
-- This is needed for the messages screen to show customer names and images

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can read their own data" ON users;
DROP POLICY IF EXISTS "Users can read other users data" ON users;
DROP POLICY IF EXISTS "Allow salon owners to read customer data" ON users;

-- Allow users to read their own data
CREATE POLICY "Users can read their own data"
ON users
FOR SELECT
USING (auth.uid() = id);

-- Allow anyone to read basic user info (name, profile image)
-- This is needed for chat screens to display user details
CREATE POLICY "Allow reading basic user info"
ON users
FOR SELECT
USING (true);

-- Note: The above policy allows reading all user data.
-- If you want to restrict it to only certain columns, you would need
-- to handle that in the application layer by only selecting specific columns.
