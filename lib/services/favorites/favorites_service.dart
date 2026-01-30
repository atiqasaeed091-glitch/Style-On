import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/models/favorite_model.dart';

class FavoritesService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get current user ID
  String? get currentUserId => _supabase.auth.currentUser?.id;

  // Add salon to favorites
  Future<void> addFavorite(String salonId) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not logged in');

      await _supabase.from('favorites').insert({
        'user_id': userId,
        'salon_id': salonId,
      });
    } catch (e) {
      print('Error adding favorite: $e');
      rethrow;
    }
  }

  // Remove salon from favorites
  Future<void> removeFavorite(String salonId) async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not logged in');

      await _supabase
          .from('favorites')
          .delete()
          .eq('user_id', userId)
          .eq('salon_id', salonId);
    } catch (e) {
      print('Error removing favorite: $e');
      rethrow;
    }
  }

  // Check if salon is in favorites
  Future<bool> isFavorite(String salonId) async {
    try {
      final userId = currentUserId;
      if (userId == null) return false;

      final response = await _supabase
          .from('favorites')
          .select()
          .eq('user_id', userId)
          .eq('salon_id', salonId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      print('Error checking favorite: $e');
      return false;
    }
  }

  // Toggle favorite status
  Future<bool> toggleFavorite(String salonId) async {
    final isFav = await isFavorite(salonId);
    
    if (isFav) {
      await removeFavorite(salonId);
      return false;
    } else {
      await addFavorite(salonId);
      return true;
    }
  }

  // Get all user favorites
  Future<List<FavoriteModel>> getUserFavorites() async {
    try {
      final userId = currentUserId;
      if (userId == null) throw Exception('User not logged in');

      final response = await _supabase
          .from('favorites')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => FavoriteModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting favorites: $e');
      return [];
    }
  }

  // Get favorite count for user
  Future<int> getUserFavoritesCount() async {
    try {
      final userId = currentUserId;
      if (userId == null) return 0;

      final response = await _supabase
          .from('favorites')
          .select()
          .eq('user_id', userId);

      return (response as List).length;
    } catch (e) {
      print('Error getting favorites count: $e');
      return 0;
    }
  }
}
