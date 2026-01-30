-- ============================================================================
-- CREATE OR UPDATE GOOGLE USER FUNCTION
-- This function bypasses RLS to allow creating users from Google Sign-In
-- ============================================================================

CREATE OR REPLACE FUNCTION create_google_user(
  p_user_id UUID,
  p_email TEXT,
  p_name TEXT,
  p_profile_image_url TEXT
)
RETURNS SETOF users
LANGUAGE plpgsql
SECURITY DEFINER -- This allows the function to bypass RLS
AS $$
BEGIN
  -- Insert or update user
  RETURN QUERY
  INSERT INTO users (id, email, name, profile_image_url, user_role, is_salon_owner)
  VALUES (p_user_id, p_email, p_name, p_profile_image_url, 'customer', false)
  ON CONFLICT (id) 
  DO UPDATE SET
    name = EXCLUDED.name,
    profile_image_url = EXCLUDED.profile_image_url,
    updated_at = NOW()
  RETURNING *;
END;
$$;

-- Grant execute permission to authenticated users
GRANT EXECUTE ON FUNCTION create_google_user(UUID, TEXT, TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION create_google_user(UUID, TEXT, TEXT, TEXT) TO anon;
