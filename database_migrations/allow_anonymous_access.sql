-- ============================================================================
-- ALLOW ANONYMOUS ACCESS FOR GOOGLE SIGN-IN USERS
-- This removes auth.uid() requirements for bookings and messages
-- ============================================================================

-- Drop existing booking policies
DROP POLICY IF EXISTS "Customers can create bookings" ON bookings;
DROP POLICY IF EXISTS "Customers can view own bookings" ON bookings;
DROP POLICY IF EXISTS "Customers can update own bookings" ON bookings;

-- Drop existing message policies  
DROP POLICY IF EXISTS "Users can insert messages in their conversations" ON messages;
DROP POLICY IF EXISTS "Users can view messages in their conversations" ON messages;

-- Create new permissive policies for bookings
CREATE POLICY "Anyone can create bookings"
  ON bookings FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Anyone can view bookings"
  ON bookings FOR SELECT
  USING (true);

CREATE POLICY "Anyone can update bookings"
  ON bookings FOR UPDATE
  USING (true);

-- Create new permissive policies for messages
CREATE POLICY "Anyone can insert messages"
  ON messages FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Anyone can view messages"
  ON messages FOR SELECT
  USING (true);

CREATE POLICY "Anyone can update messages"
  ON messages FOR UPDATE
  USING (true);
