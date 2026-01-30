-- RLS Policy for service_packages table
-- Date: 2025-11-23
-- Description: Add Row Level Security policies for service packages

-- Enable RLS (if not already enabled)
ALTER TABLE service_packages ENABLE ROW LEVEL SECURITY;

-- Policy 1: Salon owners can insert their own packages
CREATE POLICY "Salon owners can insert their own packages"
ON service_packages
FOR INSERT
WITH CHECK (
  EXISTS (
    SELECT 1 FROM salons
    WHERE salons.id = salon_id
    AND salons.owner_id = auth.uid()
  )
);

-- Policy 2: Salon owners can view their own packages
CREATE POLICY "Salon owners can view their own packages"
ON service_packages
FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM salons
    WHERE salons.id = salon_id
    AND salons.owner_id = auth.uid()
  )
);

-- Policy 3: Anyone can view available packages for salons
CREATE POLICY "Anyone can view available packages"
ON service_packages
FOR SELECT
USING (is_available = true);

-- Policy 4: Salon owners can update their own packages
CREATE POLICY "Salon owners can update their own packages"
ON service_packages
FOR UPDATE
USING (
  EXISTS (
    SELECT 1 FROM salons
    WHERE salons.id = salon_id
    AND salons.owner_id = auth.uid()
  )
);

-- Policy 5: Salon owners can delete their own packages
CREATE POLICY "Salon owners can delete their own packages"
ON service_packages
FOR DELETE
USING (
  EXISTS (
    SELECT 1 FROM salons
    WHERE salons.id = salon_id
    AND salons.owner_id = auth.uid()
  )
);

-- Also ensure package_services junction table has RLS policies
ALTER TABLE package_services ENABLE ROW LEVEL SECURITY;

-- Policy for package_services: Allow operations based on package ownership
CREATE POLICY "Package owners can manage package services"
ON package_services
FOR ALL
USING (
  EXISTS (
    SELECT 1 FROM service_packages sp
    JOIN salons s ON s.id = sp.salon_id
    WHERE sp.id = package_id
    AND s.owner_id = auth.uid()
  )
);

-- Policy for public to view package services
CREATE POLICY "Anyone can view package services"
ON package_services
FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM service_packages
    WHERE service_packages.id = package_id
    AND service_packages.is_available = true
  )
);
