-- ============================================================================
-- STYLE ON - COMPLETE DATABASE SCHEMA
-- Description: Modular database for salon booking app with dual roles
-- Features: User booking, chat, location-based salons, role switching
-- ============================================================================

-- ============================================================================
-- 1. USERS TABLE - Core user information
-- ============================================================================
CREATE TABLE IF NOT EXISTS users (
  id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  phone_number TEXT,
  profile_image_url TEXT,
  user_role TEXT DEFAULT 'customer' CHECK (user_role IN ('customer', 'salon_owner')),
  is_salon_owner BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- ============================================================================
-- 2. USER LOCATIONS - Store user location for nearby salon matching
-- ============================================================================
CREATE TABLE IF NOT EXISTS user_locations (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  address TEXT NOT NULL,
  city TEXT,
  state TEXT,
  country TEXT,
  postal_code TEXT,
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  is_primary BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  
  UNIQUE(user_id, is_primary) -- Only one primary location per user
);

-- Create index for geospatial queries
CREATE INDEX IF NOT EXISTS idx_user_locations_coords ON user_locations (latitude, longitude);

-- ============================================================================
-- 3. SALONS TABLE - Salon information (for users who are salon owners)
-- ============================================================================
CREATE TABLE IF NOT EXISTS salons (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  owner_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  name TEXT NOT NULL,
  description TEXT,
  salon_image_url TEXT,
  cover_image_url TEXT,
  
  -- Location details
  address TEXT NOT NULL,
  city TEXT,
  state TEXT,
  country TEXT,
  postal_code TEXT,
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  
  -- Business details
  phone_number TEXT,
  email TEXT,
  website TEXT,
  
  -- Ratings
  average_rating DECIMAL(3, 2) DEFAULT 0.0,
  total_reviews INTEGER DEFAULT 0,
  
  -- Status
  is_active BOOLEAN DEFAULT TRUE,
  is_verified BOOLEAN DEFAULT FALSE,
  
  -- Service availability
  offers_home_service BOOLEAN DEFAULT FALSE,
  home_service_radius_km INTEGER DEFAULT 0, -- Radius in kilometers
  
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  
  UNIQUE(owner_id) -- One salon per owner for now
);

-- Create index for geospatial queries and owner lookup
CREATE INDEX IF NOT EXISTS idx_salons_coords ON salons (latitude, longitude);
CREATE INDEX IF NOT EXISTS idx_salons_owner ON salons (owner_id);
CREATE INDEX IF NOT EXISTS idx_salons_active ON salons (is_active);

-- ============================================================================
-- 4. SALON WORKING HOURS - Operating hours for each salon
-- ============================================================================
CREATE TABLE IF NOT EXISTS salon_working_hours (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  salon_id UUID REFERENCES salons(id) ON DELETE CASCADE NOT NULL,
  day_of_week INTEGER NOT NULL CHECK (day_of_week BETWEEN 0 AND 6), -- 0=Sunday, 6=Saturday
  is_open BOOLEAN DEFAULT TRUE,
  opening_time TIME,
  closing_time TIME,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  
  UNIQUE(salon_id, day_of_week)
);

-- ============================================================================
-- 5. SERVICE CATEGORIES - Categories for salon services
-- ============================================================================
CREATE TABLE IF NOT EXISTS service_categories (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT UNIQUE NOT NULL,
  description TEXT,
  icon TEXT, -- Icon name or URL
  display_order INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Insert default categories
INSERT INTO service_categories (name, description, icon, display_order) VALUES
  ('Haircut', 'Hair cutting and styling services', 'scissors', 1),
  ('Hair Coloring', 'Hair dyeing and coloring services', 'palette', 2),
  ('Shaving & Beard', 'Shaving and beard grooming', 'razor', 3),
  ('Facial', 'Facial treatments and skin care', 'face', 4),
  ('Makeup', 'Makeup services', 'makeup', 5),
  ('Manicure & Pedicure', 'Nail care services', 'hand', 6),
  ('Massage', 'Massage and relaxation services', 'spa', 7),
  ('Waxing', 'Hair removal services', 'wax', 8)
ON CONFLICT (name) DO NOTHING;

-- ============================================================================
-- 6. SERVICES - Individual services offered by salons
-- ============================================================================
CREATE TABLE IF NOT EXISTS services (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  salon_id UUID REFERENCES salons(id) ON DELETE CASCADE NOT NULL,
  category_id UUID REFERENCES service_categories(id) ON DELETE SET NULL,
  name TEXT NOT NULL,
  description TEXT,
  price INTEGER NOT NULL, -- Price in smallest currency unit (e.g., cents, paisa)
  duration_minutes INTEGER NOT NULL,
  is_available BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_services_salon ON services (salon_id);
CREATE INDEX IF NOT EXISTS idx_services_category ON services (category_id);

-- ============================================================================
-- 7. SERVICE PACKAGES - Bundle services at discounted rates
-- ============================================================================
CREATE TABLE IF NOT EXISTS service_packages (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  salon_id UUID REFERENCES salons(id) ON DELETE CASCADE NOT NULL,
  name TEXT NOT NULL,
  description TEXT,
  price INTEGER NOT NULL,
  discount_percentage INTEGER DEFAULT 0,
  is_available BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Junction table for package services
CREATE TABLE IF NOT EXISTS package_services (
  package_id UUID REFERENCES service_packages(id) ON DELETE CASCADE,
  service_id UUID REFERENCES services(id) ON DELETE CASCADE,
  PRIMARY KEY (package_id, service_id)
);

-- ============================================================================
-- 8. BOOKINGS/APPOINTMENTS - Customer bookings
-- ============================================================================
CREATE TABLE IF NOT EXISTS bookings (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  
  -- Parties involved
  customer_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  salon_id UUID REFERENCES salons(id) ON DELETE CASCADE NOT NULL,
  
  -- Booking details
  booking_date DATE NOT NULL,
  booking_time TIME NOT NULL,
  service_type TEXT NOT NULL CHECK (service_type IN ('in_salon', 'at_home')),
  
  -- Customer location (for at_home services)
  customer_address TEXT,
  customer_latitude DECIMAL(10, 8),
  customer_longitude DECIMAL(11, 8),
  distance_km DECIMAL(6, 2), -- Distance from salon to customer
  
  -- Pricing
  subtotal INTEGER NOT NULL, -- Before tax
  tax_percentage INTEGER DEFAULT 0,
  tax_amount INTEGER DEFAULT 0,
  total_amount INTEGER NOT NULL, -- Final amount
  payment_method TEXT CHECK (payment_method IN ('cash', 'card', 'online')),
  payment_status TEXT DEFAULT 'pending' CHECK (payment_status IN ('pending', 'paid', 'refunded')),
  
  -- Status
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'in_progress', 'completed', 'cancelled')),
  cancellation_reason TEXT,
  cancelled_by UUID REFERENCES users(id), -- Who cancelled
  
  -- Timestamps
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  completed_at TIMESTAMP WITH TIME ZONE,
  cancelled_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX IF NOT EXISTS idx_bookings_customer ON bookings (customer_id);
CREATE INDEX IF NOT EXISTS idx_bookings_salon ON bookings (salon_id);
CREATE INDEX IF NOT EXISTS idx_bookings_status ON bookings (status);
CREATE INDEX IF NOT EXISTS idx_bookings_date ON bookings (booking_date);

-- ============================================================================
-- 9. BOOKING SERVICES - Services included in a booking
-- ============================================================================
CREATE TABLE IF NOT EXISTS booking_services (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  booking_id UUID REFERENCES bookings(id) ON DELETE CASCADE NOT NULL,
  service_id UUID REFERENCES services(id) ON DELETE SET NULL,
  service_name TEXT NOT NULL, -- Store name in case service is deleted
  price INTEGER NOT NULL,
  quantity INTEGER DEFAULT 1,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_booking_services_booking ON booking_services (booking_id);

-- ============================================================================
-- 10. CONVERSATIONS - Chat conversations between users and salons
-- ============================================================================
CREATE TABLE IF NOT EXISTS conversations (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  customer_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  salon_id UUID REFERENCES salons(id) ON DELETE CASCADE NOT NULL,
  last_message TEXT,
  last_message_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  
  UNIQUE(customer_id, salon_id)
);

CREATE INDEX IF NOT EXISTS idx_conversations_customer ON conversations (customer_id);
CREATE INDEX IF NOT EXISTS idx_conversations_salon ON conversations (salon_id);

-- ============================================================================
-- 11. MESSAGES - Individual chat messages
-- ============================================================================
CREATE TABLE IF NOT EXISTS messages (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  conversation_id UUID REFERENCES conversations(id) ON DELETE CASCADE NOT NULL,
  sender_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  message_text TEXT NOT NULL,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_messages_conversation ON messages (conversation_id);
CREATE INDEX IF NOT EXISTS idx_messages_created ON messages (created_at DESC);

-- ============================================================================
-- 12. REVIEWS - Customer reviews for salons
-- ============================================================================
CREATE TABLE IF NOT EXISTS reviews (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  salon_id UUID REFERENCES salons(id) ON DELETE CASCADE NOT NULL,
  customer_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  booking_id UUID REFERENCES bookings(id) ON DELETE SET NULL,
  rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT,
  
  -- Salon owner reply
  reply TEXT,
  reply_at TIMESTAMP WITH TIME ZONE,
  
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  
  UNIQUE(booking_id) -- One review per booking
);

CREATE INDEX IF NOT EXISTS idx_reviews_salon ON reviews (salon_id);
CREATE INDEX IF NOT EXISTS idx_reviews_customer ON reviews (customer_id);

-- ============================================================================
-- 13. FAVORITES - User's favorite salons
-- ============================================================================
CREATE TABLE IF NOT EXISTS favorites (
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  salon_id UUID REFERENCES salons(id) ON DELETE CASCADE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
  
  PRIMARY KEY (user_id, salon_id)
);

-- ============================================================================
-- 14. NOTIFICATIONS - User notifications
-- ============================================================================
CREATE TABLE IF NOT EXISTS notifications (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE NOT NULL,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  type TEXT NOT NULL CHECK (type IN ('booking', 'message', 'review', 'system')),
  related_id UUID, -- ID of related booking, message, etc.
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications (user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_read ON notifications (is_read);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE salons ENABLE ROW LEVEL SECURITY;
ALTER TABLE salon_working_hours ENABLE ROW LEVEL SECURITY;
ALTER TABLE service_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE services ENABLE ROW LEVEL SECURITY;
ALTER TABLE service_packages ENABLE ROW LEVEL SECURITY;
ALTER TABLE package_services ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE booking_services ENABLE ROW LEVEL SECURITY;
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- USERS POLICIES
-- ============================================================================
CREATE POLICY "Users can view own data"
  ON users FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update own data"
  ON users FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own data"
  ON users FOR INSERT
  WITH CHECK (auth.uid() = id);

-- ============================================================================
-- USER LOCATIONS POLICIES
-- ============================================================================
CREATE POLICY "Users can view own locations"
  ON user_locations FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own locations"
  ON user_locations FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own locations"
  ON user_locations FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own locations"
  ON user_locations FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================================================
-- SALONS POLICIES
-- ============================================================================
CREATE POLICY "Anyone can view active salons"
  ON salons FOR SELECT
  USING (is_active = true);

CREATE POLICY "Salon owners can create own salon"
  ON salons FOR INSERT
  WITH CHECK (auth.uid() = owner_id);

CREATE POLICY "Salon owners can update own salon"
  ON salons FOR UPDATE
  USING (auth.uid() = owner_id);

CREATE POLICY "Salon owners can delete own salon"
  ON salons FOR DELETE
  USING (auth.uid() = owner_id);

-- ============================================================================
-- SERVICE CATEGORIES POLICIES
-- ============================================================================
CREATE POLICY "Anyone can view service categories"
  ON service_categories FOR SELECT
  USING (true);

-- ============================================================================
-- SERVICES POLICIES
-- ============================================================================
CREATE POLICY "Anyone can view available services"
  ON services FOR SELECT
  USING (is_available = true);

CREATE POLICY "Salon owners can insert own services"
  ON services FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM salons
      WHERE salons.id = services.salon_id
      AND salons.owner_id = auth.uid()
    )
  );

CREATE POLICY "Salon owners can update own services"
  ON services FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM salons
      WHERE salons.id = services.salon_id
      AND salons.owner_id = auth.uid()
    )
  );

CREATE POLICY "Salon owners can delete own services"
  ON services FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM salons
      WHERE salons.id = services.salon_id
      AND salons.owner_id = auth.uid()
    )
  );

-- ============================================================================
-- BOOKINGS POLICIES
-- ============================================================================
CREATE POLICY "Customers can view own bookings"
  ON bookings FOR SELECT
  USING (auth.uid() = customer_id);

CREATE POLICY "Salon owners can view their salon bookings"
  ON bookings FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM salons
      WHERE salons.id = bookings.salon_id
      AND salons.owner_id = auth.uid()
    )
  );

CREATE POLICY "Customers can create bookings"
  ON bookings FOR INSERT
  WITH CHECK (auth.uid() = customer_id);

CREATE POLICY "Customers can update own bookings"
  ON bookings FOR UPDATE
  USING (auth.uid() = customer_id);

CREATE POLICY "Salon owners can update their salon bookings"
  ON bookings FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM salons
      WHERE salons.id = bookings.salon_id
      AND salons.owner_id = auth.uid()
    )
  );

-- ============================================================================
-- BOOKING SERVICES POLICIES
-- ============================================================================
CREATE POLICY "Users can view booking services for their bookings"
  ON booking_services FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM bookings
      WHERE bookings.id = booking_services.booking_id
      AND (bookings.customer_id = auth.uid() OR 
           EXISTS (SELECT 1 FROM salons WHERE salons.id = bookings.salon_id AND salons.owner_id = auth.uid()))
    )
  );

CREATE POLICY "Customers can insert booking services"
  ON booking_services FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM bookings
      WHERE bookings.id = booking_services.booking_id
      AND bookings.customer_id = auth.uid()
    )
  );

-- ============================================================================
-- CONVERSATIONS POLICIES
-- ============================================================================
CREATE POLICY "Users can view own conversations"
  ON conversations FOR SELECT
  USING (
    auth.uid() = customer_id OR
    EXISTS (SELECT 1 FROM salons WHERE salons.id = conversations.salon_id AND salons.owner_id = auth.uid())
  );

CREATE POLICY "Users can create conversations"
  ON conversations FOR INSERT
  WITH CHECK (
    auth.uid() = customer_id OR
    EXISTS (SELECT 1 FROM salons WHERE salons.id = conversations.salon_id AND salons.owner_id = auth.uid())
  );

CREATE POLICY "Users can update own conversations"
  ON conversations FOR UPDATE
  USING (
    auth.uid() = customer_id OR
    EXISTS (SELECT 1 FROM salons WHERE salons.id = conversations.salon_id AND salons.owner_id = auth.uid())
  );

-- ============================================================================
-- MESSAGES POLICIES
-- ============================================================================
CREATE POLICY "Users can view messages in their conversations"
  ON messages FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM conversations
      WHERE conversations.id = messages.conversation_id
      AND (conversations.customer_id = auth.uid() OR 
           EXISTS (SELECT 1 FROM salons WHERE salons.id = conversations.salon_id AND salons.owner_id = auth.uid()))
    )
  );

CREATE POLICY "Users can insert messages in their conversations"
  ON messages FOR INSERT
  WITH CHECK (
    auth.uid() = sender_id AND
    EXISTS (
      SELECT 1 FROM conversations
      WHERE conversations.id = messages.conversation_id
      AND (conversations.customer_id = auth.uid() OR 
           EXISTS (SELECT 1 FROM salons WHERE salons.id = conversations.salon_id AND salons.owner_id = auth.uid()))
    )
  );

CREATE POLICY "Users can update own messages"
  ON messages FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM conversations
      WHERE conversations.id = messages.conversation_id
      AND (conversations.customer_id = auth.uid() OR 
           EXISTS (SELECT 1 FROM salons WHERE salons.id = conversations.salon_id AND salons.owner_id = auth.uid()))
    )
  );

-- ============================================================================
-- REVIEWS POLICIES
-- ============================================================================
CREATE POLICY "Anyone can view reviews"
  ON reviews FOR SELECT
  USING (true);

CREATE POLICY "Customers can create reviews for their bookings"
  ON reviews FOR INSERT
  WITH CHECK (auth.uid() = customer_id);

CREATE POLICY "Customers can update own reviews"
  ON reviews FOR UPDATE
  USING (auth.uid() = customer_id);

CREATE POLICY "Salon owners can reply to reviews"
  ON reviews FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM salons
      WHERE salons.id = reviews.salon_id
      AND salons.owner_id = auth.uid()
    )
  );

-- ============================================================================
-- FAVORITES POLICIES
-- ============================================================================
CREATE POLICY "Users can view own favorites"
  ON favorites FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can add favorites"
  ON favorites FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can remove favorites"
  ON favorites FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================================================
-- NOTIFICATIONS POLICIES
-- ============================================================================
CREATE POLICY "Users can view own notifications"
  ON notifications FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can update own notifications"
  ON notifications FOR UPDATE
  USING (auth.uid() = user_id);

-- ============================================================================
-- FUNCTIONS AND TRIGGERS
-- ============================================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = timezone('utc'::text, now());
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply updated_at triggers
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_locations_updated_at BEFORE UPDATE ON user_locations
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_salons_updated_at BEFORE UPDATE ON salons
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_services_updated_at BEFORE UPDATE ON services
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_service_packages_updated_at BEFORE UPDATE ON service_packages
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_bookings_updated_at BEFORE UPDATE ON bookings
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_conversations_updated_at BEFORE UPDATE ON conversations
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_reviews_updated_at BEFORE UPDATE ON reviews
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Function to update salon rating when review is added/updated
CREATE OR REPLACE FUNCTION update_salon_rating()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE salons
  SET 
    average_rating = (
      SELECT ROUND(AVG(rating)::numeric, 2)
      FROM reviews
      WHERE salon_id = NEW.salon_id
    ),
    total_reviews = (
      SELECT COUNT(*)
      FROM reviews
      WHERE salon_id = NEW.salon_id
    )
  WHERE id = NEW.salon_id;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_salon_rating_on_review
  AFTER INSERT OR UPDATE ON reviews
  FOR EACH ROW EXECUTE FUNCTION update_salon_rating();

-- Function to update conversation's last message
CREATE OR REPLACE FUNCTION update_conversation_last_message()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE conversations
  SET 
    last_message = NEW.message_text,
    last_message_at = NEW.created_at
  WHERE id = NEW.conversation_id;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_conversation_on_message
  AFTER INSERT ON messages
  FOR EACH ROW EXECUTE FUNCTION update_conversation_last_message();

-- ============================================================================
-- HELPER FUNCTIONS FOR LOCATION-BASED QUERIES
-- ============================================================================

-- Function to calculate distance between two coordinates (Haversine formula)
CREATE OR REPLACE FUNCTION calculate_distance(
  lat1 DECIMAL,
  lon1 DECIMAL,
  lat2 DECIMAL,
  lon2 DECIMAL
)
RETURNS DECIMAL AS $$
DECLARE
  earth_radius DECIMAL := 6371; -- Earth radius in kilometers
  dlat DECIMAL;
  dlon DECIMAL;
  a DECIMAL;
  c DECIMAL;
BEGIN
  dlat := radians(lat2 - lat1);
  dlon := radians(lon2 - lon1);
  
  a := sin(dlat/2) * sin(dlat/2) + 
       cos(radians(lat1)) * cos(radians(lat2)) * 
       sin(dlon/2) * sin(dlon/2);
  
  c := 2 * atan2(sqrt(a), sqrt(1-a));
  
  RETURN earth_radius * c;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Function to get nearby salons based on user location
CREATE OR REPLACE FUNCTION get_nearby_salons(
  user_lat DECIMAL,
  user_lon DECIMAL,
  radius_km INTEGER DEFAULT 50
)
RETURNS TABLE (
  salon_id UUID,
  salon_name TEXT,
  distance_km DECIMAL
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    s.id,
    s.name,
    calculate_distance(user_lat, user_lon, s.latitude, s.longitude) as distance
  FROM salons s
  WHERE 
    s.is_active = true
    AND s.latitude IS NOT NULL
    AND s.longitude IS NOT NULL
    AND calculate_distance(user_lat, user_lon, s.latitude, s.longitude) <= radius_km
  ORDER BY distance;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- VIEWS FOR COMMON QUERIES
-- ============================================================================

-- View for salon summary with ratings
CREATE OR REPLACE VIEW salon_summary AS
SELECT 
  s.id,
  s.owner_id,
  s.name,
  s.description,
  s.salon_image_url,
  s.address,
  s.city,
  s.state,
  s.latitude,
  s.longitude,
  s.average_rating,
  s.total_reviews,
  s.is_active,
  s.offers_home_service,
  s.home_service_radius_km,
  COUNT(DISTINCT srv.id) as total_services
FROM salons s
LEFT JOIN services srv ON srv.salon_id = s.id AND srv.is_available = true
GROUP BY s.id;

-- View for booking details with customer and salon info
CREATE OR REPLACE VIEW booking_details AS
SELECT 
  b.id as booking_id,
  b.booking_date,
  b.booking_time,
  b.service_type,
  b.status,
  b.total_amount,
  b.payment_method,
  b.payment_status,
  
  -- Customer info
  u.id as customer_id,
  u.name as customer_name,
  u.phone_number as customer_phone,
  u.profile_image_url as customer_image,
  
  -- Salon info
  s.id as salon_id,
  s.name as salon_name,
  s.salon_image_url,
  s.address as salon_address,
  s.phone_number as salon_phone,
  
  -- Services
  ARRAY_AGG(bs.service_name) as services,
  
  b.created_at,
  b.updated_at
FROM bookings b
JOIN users u ON u.id = b.customer_id
JOIN salons s ON s.id = b.salon_id
LEFT JOIN booking_services bs ON bs.booking_id = b.id
GROUP BY b.id, u.id, u.name, u.phone_number, u.profile_image_url,
         s.id, s.name, s.salon_image_url, s.address, s.phone_number;

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================

-- Additional indexes for common queries
CREATE INDEX IF NOT EXISTS idx_bookings_customer_status ON bookings (customer_id, status);
CREATE INDEX IF NOT EXISTS idx_bookings_salon_status ON bookings (salon_id, status);
CREATE INDEX IF NOT EXISTS idx_bookings_salon_date ON bookings (salon_id, booking_date);
CREATE INDEX IF NOT EXISTS idx_messages_conversation_created ON messages (conversation_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_reviews_salon_rating ON reviews (salon_id, rating);

-- ============================================================================
-- SAMPLE DATA INSERTION (Optional - for testing)
-- ============================================================================

-- Note: Sample data can be inserted after user signup via the app
-- This is just the schema structure

COMMENT ON TABLE users IS 'Core user table supporting both customer and salon owner roles';
COMMENT ON TABLE salons IS 'Salon information for users who are salon owners';
COMMENT ON TABLE bookings IS 'Customer appointments/bookings with salons';
COMMENT ON TABLE messages IS 'Chat messages between customers and salons';
COMMENT ON TABLE reviews IS 'Customer reviews and salon owner replies';

-- ============================================================================
-- END OF SCHEMA
-- ============================================================================
