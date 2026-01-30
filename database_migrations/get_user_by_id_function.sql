-- ============================================================================
-- GET USER BY ID FUNCTION (bypasses RLS)
-- This function allows reading user data by ID without authentication
-- ============================================================================

CREATE OR REPLACE FUNCTION get_user_by_id(p_user_id UUID)
RETURNS SETOF users
LANGUAGE plpgsql
SECURITY DEFINER -- This allows the function to bypass RLS
AS $$
BEGIN
  RETURN QUERY
  SELECT * FROM users WHERE id = p_user_id LIMIT 1;
END;
$$;

-- Grant execute permission to everyone
GRANT EXECUTE ON FUNCTION get_user_by_id(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION get_user_by_id(UUID) TO anon;
