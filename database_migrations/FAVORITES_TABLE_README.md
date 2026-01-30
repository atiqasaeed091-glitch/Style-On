# Favorites Table Migration

## Overview
This migration creates a `favorites` table that allows users to save their favorite salons for quick access.

## Table Structure

### favorites
- **user_id** (UUID, Foreign Key → users.id): The user who favorited the salon
- **salon_id** (UUID, Foreign Key → salons.id): The salon that was favorited
- **created_at** (TIMESTAMP): When the salon was added to favorites
- **Primary Key**: Composite key of (user_id, salon_id) - prevents duplicate favorites

## Features

### Indexes
- `idx_favorites_user`: Fast lookup of a user's favorites
- `idx_favorites_salon`: Fast lookup of how many users favorited a salon

### Row Level Security (RLS)
- ✅ Users can only view their own favorites
- ✅ Users can only add salons to their own favorites
- ✅ Users can only remove from their own favorites
- ✅ Users cannot modify other users' favorites

### Helper Functions

1. **is_salon_favorited(user_id, salon_id)**
   - Returns boolean indicating if a salon is favorited by a user
   - Usage: `SELECT is_salon_favorited('user-uuid', 'salon-uuid');`

2. **get_user_favorites_count(user_id)**
   - Returns total number of favorites for a user
   - Usage: `SELECT get_user_favorites_count('user-uuid');`

3. **get_salon_favorites_count(salon_id)**
   - Returns how many users favorited a salon
   - Usage: `SELECT get_salon_favorites_count('salon-uuid');`

### Views

**user_favorite_salons**
- Joins favorites with salon details
- Only shows active salons
- Includes all relevant salon information (name, location, rating, etc.)

## How to Apply This Migration

### Option 1: Supabase Dashboard
1. Go to your Supabase project dashboard
2. Navigate to **SQL Editor**
3. Copy the contents of `create_favorites_table.sql`
4. Paste and run the SQL

### Option 2: Supabase CLI
```bash
# If you have Supabase CLI installed
supabase db push
```

### Option 3: Direct SQL Execution
```bash
# Using psql or your preferred PostgreSQL client
psql -h your-db-host -U postgres -d postgres -f database_migrations/create_favorites_table.sql
```

## Usage Examples

### Add a salon to favorites
```sql
INSERT INTO favorites (user_id, salon_id)
VALUES ('user-uuid-here', 'salon-uuid-here');
```

### Remove a salon from favorites
```sql
DELETE FROM favorites
WHERE user_id = 'user-uuid-here'
AND salon_id = 'salon-uuid-here';
```

### Get all favorites for a user (with salon details)
```sql
SELECT * FROM user_favorite_salons
WHERE user_id = 'user-uuid-here'
ORDER BY favorited_at DESC;
```

### Check if a salon is favorited
```sql
SELECT is_salon_favorited('user-uuid-here', 'salon-uuid-here');
```

### Get count of user's favorites
```sql
SELECT get_user_favorites_count('user-uuid-here');
```

### Get count of how many users favorited a salon
```sql
SELECT get_salon_favorites_count('salon-uuid-here');
```

## Next Steps

After applying this migration, you'll need to:

1. **Create a Dart/Flutter model** for favorites
2. **Create a FavoritesService** to interact with the table
3. **Add UI components** for the favorite button (heart icon)
4. **Update salon list views** to show favorite status
5. **Create a favorites screen** to display all favorited salons

## Notes

- The composite primary key (user_id, salon_id) prevents users from favoriting the same salon multiple times
- When a user or salon is deleted, their favorites are automatically removed (ON DELETE CASCADE)
- All operations respect Row Level Security, ensuring users can only manage their own favorites
