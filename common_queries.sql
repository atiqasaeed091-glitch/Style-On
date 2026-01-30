-- ============================================================================
-- COMMON QUERIES FOR STYLE ON APP
-- Quick reference for frequently used database queries
-- ============================================================================

-- ============================================================================
-- USER QUERIES
-- ============================================================================

-- Get user profile with location
SELECT 
  u.*,
  ul.address,
  ul.city,
  ul.latitude,
  ul.longitude
FROM users u
LEFT JOIN user_locations ul ON ul.user_id = u.id AND ul.is_primary = true
WHERE u.id = 'user-uuid';

-- Switch user role
UPDATE users 
SET user_role = 'salon_owner' -- or 'customer'
WHERE id = 'user-uuid';

-- Check if user owns a salon
SELECT 
  u.id,
  u.name,
  u.is_salon_owner,
  s.id as salon_id,
  s.name as salon_name
FROM users u
LEFT JOIN salons s ON s.owner_id = u.id
WHERE u.id = 'user-uuid';

-- ============================================================================
-- SALON DISCOVERY QUERIES
-- ============================================================================

-- Get nearby salons (using helper function)
SELECT * FROM get_nearby_salons(
  33.5651,  -- user latitude
  73.0169,  -- user longitude
  20        -- radius in km
);

-- Get salon details with services count
SELECT * FROM salon_summary
WHERE is_active = true
ORDER BY average_rating DESC, total_reviews DESC;

-- Get salons by city
SELECT * FROM salon_summary
WHERE city = 'Rawalpindi'
  AND is_active = true
ORDER BY average_rating DESC;

-- Get salons offering home service
SELECT * FROM salon_summary
WHERE offers_home_service = true
  AND is_active = true;

-- Search salons by name
SELECT * FROM salon_summary
WHERE LOWER(name) LIKE '%' || LOWER('beauty') || '%'
  AND is_active = true;

-- ============================================================================
-- SERVICES QUERIES
-- ============================================================================

-- Get all services for a salon
SELECT 
  s.*,
  sc.name as category_name,
  sc.icon as category_icon
FROM services s
LEFT JOIN service_categories sc ON sc.id = s.category_id
WHERE s.salon_id = 'salon-uuid'
  AND s.is_available = true
ORDER BY sc.display_order, s.name;

-- Get services by category
SELECT * FROM services
WHERE category_id = 'category-uuid'
  AND is_available = true
ORDER BY price;

-- Get service packages for a salon
SELECT 
  sp.*,
  ARRAY_AGG(s.name) as services
FROM service_packages sp
LEFT JOIN package_services ps ON ps.package_id = sp.id
LEFT JOIN services s ON s.id = ps.service_id
WHERE sp.salon_id = 'salon-uuid'
  AND sp.is_available = true
GROUP BY sp.id;

-- ============================================================================
-- BOOKING QUERIES - CUSTOMER SIDE
-- ============================================================================

-- Get customer's upcoming bookings
SELECT * FROM booking_details
WHERE customer_id = 'user-uuid'
  AND booking_date >= CURRENT_DATE
  AND status IN ('pending', 'confirmed')
ORDER BY booking_date, booking_time;

-- Get customer's past bookings
SELECT * FROM booking_details
WHERE customer_id = 'user-uuid'
  AND (
    booking_date < CURRENT_DATE
    OR status IN ('completed', 'cancelled')
  )
ORDER BY booking_date DESC, booking_time DESC;

-- Get customer's completed bookings (for review)
SELECT * FROM booking_details
WHERE customer_id = 'user-uuid'
  AND status = 'completed'
  AND id NOT IN (SELECT booking_id FROM reviews WHERE booking_id IS NOT NULL)
ORDER BY booking_date DESC;

-- Create a new booking
INSERT INTO bookings (
  customer_id,
  salon_id,
  booking_date,
  booking_time,
  service_type,
  subtotal,
  tax_percentage,
  tax_amount,
  total_amount,
  payment_method,
  status
) VALUES (
  'customer-uuid',
  'salon-uuid',
  '2025-03-15',
  '10:00:00',
  'in_salon',
  2000,
  15,
  300,
  2300,
  'cash',
  'pending'
) RETURNING *;

-- Add services to booking
INSERT INTO booking_services (booking_id, service_id, service_name, price, quantity)
VALUES 
  ('booking-uuid', 'service-1-uuid', 'Haircut', 1500, 1),
  ('booking-uuid', 'service-2-uuid', 'Shave', 500, 1);

-- Cancel booking
UPDATE bookings
SET 
  status = 'cancelled',
  cancellation_reason = 'Customer requested cancellation',
  cancelled_by = 'user-uuid',
  cancelled_at = NOW()
WHERE id = 'booking-uuid'
  AND customer_id = 'user-uuid';

-- ============================================================================
-- BOOKING QUERIES - SALON OWNER SIDE
-- ============================================================================

-- Get salon's today's bookings
SELECT * FROM booking_details
WHERE salon_id = 'salon-uuid'
  AND booking_date = CURRENT_DATE
ORDER BY booking_time;

-- Get salon's pending bookings count
SELECT COUNT(*) as pending_count
FROM bookings
WHERE salon_id = 'salon-uuid'
  AND status = 'pending';

-- Get salon's upcoming appointments
SELECT * FROM booking_details
WHERE salon_id = 'salon-uuid'
  AND booking_date >= CURRENT_DATE
  AND status IN ('pending', 'confirmed')
ORDER BY booking_date, booking_time;

-- Get salon's completed bookings today
SELECT COUNT(*) as completed_today
FROM bookings
WHERE salon_id = 'salon-uuid'
  AND booking_date = CURRENT_DATE
  AND status = 'completed';

-- Confirm booking
UPDATE bookings
SET status = 'confirmed'
WHERE id = 'booking-uuid'
  AND salon_id = 'salon-uuid'
  AND status = 'pending';

-- Mark booking as in progress
UPDATE bookings
SET status = 'in_progress'
WHERE id = 'booking-uuid'
  AND salon_id = 'salon-uuid';

-- Complete booking
UPDATE bookings
SET 
  status = 'completed',
  completed_at = NOW()
WHERE id = 'booking-uuid'
  AND salon_id = 'salon-uuid';

-- ============================================================================
-- CHAT QUERIES
-- ============================================================================

-- Get user's conversations with unread count
SELECT 
  c.*,
  s.name as salon_name,
  s.salon_image_url,
  COUNT(m.id) FILTER (WHERE NOT m.is_read AND m.sender_id != 'user-uuid') as unread_count
FROM conversations c
JOIN salons s ON s.id = c.salon_id
LEFT JOIN messages m ON m.conversation_id = c.id
WHERE c.customer_id = 'user-uuid'
GROUP BY c.id, s.name, s.salon_image_url
ORDER BY c.last_message_at DESC NULLS LAST;

-- Get conversation messages
SELECT 
  m.*,
  u.name as sender_name,
  u.profile_image_url as sender_image
FROM messages m
JOIN users u ON u.id = m.sender_id
WHERE m.conversation_id = 'conversation-uuid'
ORDER BY m.created_at ASC;

-- Create or get conversation
INSERT INTO conversations (customer_id, salon_id)
VALUES ('customer-uuid', 'salon-uuid')
ON CONFLICT (customer_id, salon_id) 
DO UPDATE SET updated_at = NOW()
RETURNING *;

-- Send message
INSERT INTO messages (conversation_id, sender_id, message_text)
VALUES ('conversation-uuid', 'sender-uuid', 'Hello, is this service available?')
RETURNING *;

-- Mark messages as read
UPDATE messages
SET is_read = true
WHERE conversation_id = 'conversation-uuid'
  AND sender_id != 'current-user-uuid'
  AND NOT is_read;

-- ============================================================================
-- REVIEWS QUERIES
-- ============================================================================

-- Get salon reviews
SELECT 
  r.*,
  u.name as customer_name,
  u.profile_image_url as customer_image
FROM reviews r
JOIN users u ON u.id = r.customer_id
WHERE r.salon_id = 'salon-uuid'
ORDER BY r.created_at DESC;

-- Create review
INSERT INTO reviews (
  salon_id,
  customer_id,
  booking_id,
  rating,
  comment
) VALUES (
  'salon-uuid',
  'customer-uuid',
  'booking-uuid',
  5,
  'Excellent service! Very professional.'
) RETURNING *;

-- Salon owner reply to review
UPDATE reviews
SET 
  reply = 'Thank you for your feedback! We appreciate your business.',
  reply_at = NOW()
WHERE id = 'review-uuid'
  AND salon_id = 'salon-uuid';

-- Get average rating for salon
SELECT 
  AVG(rating) as average_rating,
  COUNT(*) as total_reviews
FROM reviews
WHERE salon_id = 'salon-uuid';

-- ============================================================================
-- FAVORITES QUERIES
-- ============================================================================

-- Get user's favorite salons
SELECT 
  s.*,
  f.created_at as favorited_at
FROM favorites f
JOIN salon_summary s ON s.id = f.salon_id
WHERE f.user_id = 'user-uuid'
ORDER BY f.created_at DESC;

-- Add to favorites
INSERT INTO favorites (user_id, salon_id)
VALUES ('user-uuid', 'salon-uuid')
ON CONFLICT (user_id, salon_id) DO NOTHING;

-- Remove from favorites
DELETE FROM favorites
WHERE user_id = 'user-uuid'
  AND salon_id = 'salon-uuid';

-- Check if salon is favorited
SELECT EXISTS (
  SELECT 1 FROM favorites
  WHERE user_id = 'user-uuid'
    AND salon_id = 'salon-uuid'
) as is_favorite;

-- ============================================================================
-- SALON MANAGEMENT QUERIES
-- ============================================================================

-- Create salon (when user becomes salon owner)
INSERT INTO salons (
  owner_id,
  name,
  description,
  address,
  city,
  state,
  latitude,
  longitude,
  phone_number,
  offers_home_service,
  home_service_radius_km
) VALUES (
  'owner-uuid',
  'Elegant Beauty Salon',
  'Professional beauty services',
  '123 Main Street, Rawalpindi',
  'Rawalpindi',
  'Punjab',
  33.5651,
  73.0169,
  '+92-300-1234567',
  true,
  15
) RETURNING *;

-- Update salon profile
UPDATE salons
SET 
  name = 'New Salon Name',
  description = 'Updated description',
  salon_image_url = 'https://example.com/image.jpg'
WHERE owner_id = 'owner-uuid';

-- Set salon working hours
INSERT INTO salon_working_hours (salon_id, day_of_week, is_open, opening_time, closing_time)
VALUES
  ('salon-uuid', 1, true, '09:00', '18:00'), -- Monday
  ('salon-uuid', 2, true, '09:00', '18:00'), -- Tuesday
  ('salon-uuid', 3, true, '09:00', '18:00'), -- Wednesday
  ('salon-uuid', 4, true, '09:00', '18:00'), -- Thursday
  ('salon-uuid', 5, true, '09:00', '18:00'), -- Friday
  ('salon-uuid', 6, true, '10:00', '16:00'), -- Saturday
  ('salon-uuid', 0, false, NULL, NULL)       -- Sunday (closed)
ON CONFLICT (salon_id, day_of_week) 
DO UPDATE SET 
  is_open = EXCLUDED.is_open,
  opening_time = EXCLUDED.opening_time,
  closing_time = EXCLUDED.closing_time;

-- Add service to salon
INSERT INTO services (
  salon_id,
  category_id,
  name,
  description,
  price,
  duration_minutes
) VALUES (
  'salon-uuid',
  'category-uuid',
  'Men''s Haircut',
  'Professional haircut with styling',
  150000, -- RS 1500 in paisa
  45
) RETURNING *;

-- ============================================================================
-- ANALYTICS QUERIES
-- ============================================================================

-- Salon revenue by date range
SELECT 
  booking_date,
  COUNT(*) as total_bookings,
  SUM(total_amount) as revenue
FROM bookings
WHERE salon_id = 'salon-uuid'
  AND status = 'completed'
  AND booking_date BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY booking_date
ORDER BY booking_date;

-- Popular services
SELECT 
  bs.service_name,
  COUNT(*) as booking_count,
  SUM(bs.price * bs.quantity) as revenue
FROM booking_services bs
JOIN bookings b ON b.id = bs.booking_id
WHERE b.salon_id = 'salon-uuid'
  AND b.status = 'completed'
GROUP BY bs.service_name
ORDER BY booking_count DESC;

-- Customer retention (repeat customers)
SELECT 
  customer_id,
  COUNT(*) as total_bookings
FROM bookings
WHERE salon_id = 'salon-uuid'
  AND status = 'completed'
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY total_bookings DESC;

-- ============================================================================
-- NOTIFICATIONS QUERIES
-- ============================================================================

-- Get user notifications
SELECT * FROM notifications
WHERE user_id = 'user-uuid'
ORDER BY created_at DESC
LIMIT 50;

-- Get unread notifications count
SELECT COUNT(*) as unread_count
FROM notifications
WHERE user_id = 'user-uuid'
  AND NOT is_read;

-- Mark notification as read
UPDATE notifications
SET is_read = true
WHERE id = 'notification-uuid'
  AND user_id = 'user-uuid';

-- Mark all notifications as read
UPDATE notifications
SET is_read = true
WHERE user_id = 'user-uuid'
  AND NOT is_read;

-- Create notification (typically done via trigger, but can be manual)
INSERT INTO notifications (user_id, title, body, type, related_id)
VALUES (
  'user-uuid',
  'Booking Confirmed',
  'Your appointment at Elegant Salon has been confirmed for March 15, 2025',
  'booking',
  'booking-uuid'
);

-- ============================================================================
-- UTILITY QUERIES
-- ============================================================================

-- Get all service categories
SELECT * FROM service_categories
ORDER BY display_order;

-- Check database statistics
SELECT 
  schemaname,
  tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- Get table row counts
SELECT 
  schemaname,
  tablename,
  n_live_tup as row_count
FROM pg_stat_user_tables
WHERE schemaname = 'public'
ORDER BY n_live_tup DESC;
