-- Fix create_google_user to update existing users instead of failing
-- Drop existing function first
DROP FUNCTION IF EXISTS create_google_user(uuid, text, text, text);

CREATE OR REPLACE FUNCTION create_google_user(
    p_user_id UUID,
    p_email TEXT,
    p_name TEXT,
    p_profile_image_url TEXT DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    -- Use INSERT ... ON CONFLICT to update existing users
    INSERT INTO users (
        id,
        email,
        name,
        profile_image_url,
        user_role,
        is_salon_owner,
        created_at,
        updated_at
    )
    VALUES (
        p_user_id,
        p_email,
        p_name,
        p_profile_image_url,
        'customer',
        false,
        NOW(),
        NOW()
    )
    ON CONFLICT (email) 
    DO UPDATE SET
        id = EXCLUDED.id,
        name = EXCLUDED.name,
        profile_image_url = COALESCE(EXCLUDED.profile_image_url, users.profile_image_url),
        updated_at = NOW();
END;
$$;
