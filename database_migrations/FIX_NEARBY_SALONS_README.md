# Fix for get_nearby_salons Error

## Problem
The `get_nearby_salons` RPC function was trying to access a `city` column that doesn't exist in the `salons` table.

## Solution
Run the SQL migration file to update the function to use `latitude` and `longitude` instead.

## Steps to Fix

### Option 1: Using Supabase Dashboard (Recommended)
1. Go to your Supabase Dashboard: https://qdsmsowxrbuclaekebna.supabase.co
2. Navigate to **SQL Editor**
3. Copy and paste the contents of `database_migrations/fix_get_nearby_salons.sql`
4. Click **Run** to execute the migration

### Option 2: Using Command Line
```bash
# Navigate to the project directory
cd "/Users/talalrafiq/Desktop/atiqa project/myapp"

# Run the migration using Supabase CLI (if installed)
supabase db execute -f database_migrations/fix_get_nearby_salons.sql
```

## What Changed
- Removed the non-existent `city` column from the return type
- Added `latitude` and `longitude` to the return type
- The function now properly returns salon coordinates for distance calculations
- All salons are filtered by their geographic coordinates (latitude/longitude)

## After Running the Migration
The app will be able to:
- Find nearby salons based on user's current location
- Calculate accurate distances using latitude/longitude
- Display salons sorted by distance from the user
