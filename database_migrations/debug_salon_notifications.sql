-- Check FCM tokens for salon owners
SELECT 
    id,
    name,
    email,
    user_role,
    is_salon_owner,
    fcm_token,
    updated_at
FROM users
WHERE is_salon_owner = true
ORDER BY updated_at DESC;

-- Check recent messages sent by customers to salon owners
SELECT 
    m.id,
    m.conversation_id,
    m.sender_id,
    m.message_text,
    m.created_at,
    c.customer_id,
    c.salon_id,
    u_customer.name as customer_name,
    u_customer.fcm_token as customer_token,
    s.owner_id as salon_owner_id
FROM messages m
JOIN conversations c ON m.conversation_id = c.id
JOIN users u_customer ON c.customer_id = u_customer.id
JOIN salons s ON c.salon_id = s.id
WHERE m.sender_id = c.customer_id  -- Messages from customer
ORDER BY m.created_at DESC
LIMIT 5;

-- Check salon owner FCM tokens
SELECT 
    u.id as owner_id,
    u.name as owner_name,
    u.fcm_token as owner_fcm_token,
    s.id as salon_id,
    s.name as salon_name
FROM users u
JOIN salons s ON s.owner_id = u.id
WHERE u.is_salon_owner = true;
