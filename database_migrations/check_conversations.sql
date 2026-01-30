-- Check if conversations exist for recent messages
SELECT 
    m.id as message_id,
    m.conversation_id,
    m.sender_id,
    m.message_text,
    m.created_at as message_time,
    c.id as conv_exists,
    c.customer_id,
    c.salon_id
FROM messages m
LEFT JOIN conversations c ON m.conversation_id = c.id
ORDER BY m.created_at DESC
LIMIT 10;

-- Check all conversations
SELECT * FROM conversations ORDER BY created_at DESC LIMIT 5;
