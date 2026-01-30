-- ============================================================================
-- GET USER BY EMAIL FUNCTION (bypasses RLS)
-- This function allows reading user data by email without authentication
-- ============================================================================

CREATE OR REPLACE FUNCTION get_user_by_email(p_email TEXT)
RETURNS SETOF users
LANGUAGE plpgsql
SECURITY DEFINER -- This allows the function to bypass RLS
AS $$
BEGIN
  RETURN QUERY
  SELECT * FROM users WHERE email = p_email LIMIT 1;
END;
$$;

-- Grant execute permission to everyone
GRANT EXECUTE ON FUNCTION get_user_by_email(TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION get_user_by_email(TEXT) TO anon;
