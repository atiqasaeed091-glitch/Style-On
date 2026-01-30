-- ============================================================================
-- FAVORITES TABLE MIGRATION
-- Description: Create table for users to save their favorite salons
-- Date: 2025-12-02
-- ============================================================================

-- Create the favorites table if it doesn't exist
CREATE TABLE IF NOT EXISTS favorites (
  user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  salon_id UUID REFERENCES salons(id) ON DELETE CASCADE NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  
  PRIMARY KEY (user_id, salon_id)
);

-- Create index for faster queries by user
CREATE INDEX IF NOT EXISTS idx_favorites_user ON favorites (user_id);

-- Create index for faster queries by salon (to see how many users favorited a salon)
CREATE INDEX IF NOT EXISTS idx_favorites_salon ON favorites (salon_id);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

-- Enable RLS on the favorites table
ALTER TABLE favorites ENABLE ROW LEVEL SECURITY;

-- Policy: Users can view their own favorites
DROP POLICY IF EXISTS "Users can view own favorites" ON favorites;
CREATE POLICY "Users can view own favorites"
  ON favorites FOR SELECT
  USING (auth.uid() = user_id);

-- Policy: Users can add salons to their favorites
DROP POLICY IF EXISTS "Users can add favorites" ON favorites;
CREATE POLICY "Users can add favorites"
  ON favorites FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Policy: Users can remove salons from their favorites
DROP POLICY IF EXISTS "Users can remove favorites" ON favorites;
CREATE POLICY "Users can remove favorites"
  ON favorites FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================================================
-- HELPER FUNCTIONS
-- ============================================================================

-- Function to check if a salon is favorited by a user
CREATE OR REPLACE FUNCTION is_salon_favorited(
  p_user_id UUID,
  p_salon_id UUID
)
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM favorites
    WHERE user_id = p_user_id
    AND salon_id = p_salon_id
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get user's favorite salons count
CREATE OR REPLACE FUNCTION get_user_favorites_count(
  p_user_id UUID
)
RETURNS INTEGER AS $$
BEGIN
  RETURN (
    SELECT COUNT(*)
    FROM favorites
    WHERE user_id = p_user_id
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get salon's favorites count (how many users favorited it)
CREATE OR REPLACE FUNCTION get_salon_favorites_count(
  p_salon_id UUID
)
RETURNS INTEGER AS $$
BEGIN
  RETURN (
    SELECT COUNT(*)
    FROM favorites
    WHERE salon_id = p_salon_id
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- VIEW FOR USER FAVORITES WITH SALON DETAILS
-- ============================================================================

CREATE OR REPLACE VIEW user_favorite_salons AS
SELECT 
  f.user_id,
  f.salon_id,
  f.created_at as favorited_at,
  s.name as salon_name,
  s.tagline,
  s.description as salon_description,
  s.salon_image_url,
  s.address,
  s.latitude,
  s.longitude,
  s.phone_number,
  s.average_rating,
  s.total_reviews,
  s.offers_home_service,
  s.home_service_radius_km,
  s.is_active,
  s.is_verified
FROM favorites f
INNER JOIN salons s ON f.salon_id = s.id
WHERE s.is_active = true;

-- Grant access to the view
GRANT SELECT ON user_favorite_salons TO authenticated;

-- ============================================================================
-- COMMENTS FOR DOCUMENTATION
-- ============================================================================

COMMENT ON TABLE favorites IS 'Stores user favorite salons for quick access';
COMMENT ON COLUMN favorites.user_id IS 'Reference to the user who favorited the salon';
COMMENT ON COLUMN favorites.salon_id IS 'Reference to the favorited salon';
COMMENT ON COLUMN favorites.created_at IS 'Timestamp when the salon was added to favorites';
