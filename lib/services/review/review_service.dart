import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/models/review_model.dart';

class ReviewService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Check if a review already exists for a booking
  Future<bool> hasReviewForBooking(String bookingId) async {
    try {
      final response = await _supabase
          .from('reviews')
          .select('id')
          .eq('booking_id', bookingId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      print('Error checking review existence: $e');
      return false;
    }
  }

  /// Get review for a specific booking
  Future<ReviewModel?> getReviewForBooking(String bookingId) async {
    try {
      final response = await _supabase
          .from('reviews')
          .select()
          .eq('booking_id', bookingId)
          .maybeSingle();

      if (response != null) {
        return ReviewModel.fromJson(response);
      }
      return null;
    } catch (e) {
      print('Error getting review for booking: $e');
      return null;
    }
  }

  /// Create a new review
  Future<ReviewModel?> createReview({
    required String salonId,
    required String customerId,
    required String bookingId,
    required int rating,
    String? comment,
  }) async {
    try {
      // First check if review already exists
      final existingReview = await hasReviewForBooking(bookingId);
      if (existingReview) {
        print('Review already exists for this booking');
        return null;
      }

      final response = await _supabase
          .from('reviews')
          .insert({
            'salon_id': salonId,
            'customer_id': customerId,
            'booking_id': bookingId,
            'rating': rating,
            'comment': comment,
          })
          .select()
          .single();

      return ReviewModel.fromJson(response);
    } catch (e) {
      print('Error creating review: $e');
      return null;
    }
  }

  /// Update an existing review
  Future<ReviewModel?> updateReview({
    required String reviewId,
    required int rating,
    String? comment,
  }) async {
    try {
      final response = await _supabase
          .from('reviews')
          .update({
            'rating': rating,
            'comment': comment,
          })
          .eq('id', reviewId)
          .select()
          .single();

      return ReviewModel.fromJson(response);
    } catch (e) {
      print('Error updating review: $e');
      return null;
    }
  }

  /// Get all reviews for a salon
  Future<List<ReviewModel>> getSalonReviews(String salonId) async {
    try {
      final response = await _supabase
          .from('reviews')
          .select()
          .eq('salon_id', salonId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ReviewModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting salon reviews: $e');
      return [];
    }
  }

  /// Get all reviews by a customer
  Future<List<ReviewModel>> getCustomerReviews(String customerId) async {
    try {
      final response = await _supabase
          .from('reviews')
          .select()
          .eq('customer_id', customerId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => ReviewModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error getting customer reviews: $e');
      return [];
    }
  }

  /// Add salon owner reply to a review
  Future<ReviewModel?> addReply({
    required String reviewId,
    required String reply,
  }) async {
    try {
      final response = await _supabase
          .from('reviews')
          .update({
            'reply': reply,
            'reply_at': DateTime.now().toIso8601String(),
          })
          .eq('id', reviewId)
          .select()
          .single();

      return ReviewModel.fromJson(response);
    } catch (e) {
      print('Error adding reply to review: $e');
      return null;
    }
  }

  /// Delete a review (only if allowed by RLS policies)
  Future<bool> deleteReview(String reviewId) async {
    try {
      await _supabase
          .from('reviews')
          .delete()
          .eq('id', reviewId);

      return true;
    } catch (e) {
      print('Error deleting review: $e');
      return false;
    }
  }

  /// Get average rating for a salon
  Future<double> getSalonAverageRating(String salonId) async {
    try {
      final response = await _supabase
          .from('salons')
          .select('average_rating')
          .eq('id', salonId)
          .single();

      return (response['average_rating'] as num?)?.toDouble() ?? 0.0;
    } catch (e) {
      print('Error getting salon average rating: $e');
      return 0.0;
    }
  }

  /// Get total review count for a salon
  Future<int> getSalonReviewCount(String salonId) async {
    try {
      final response = await _supabase
          .from('salons')
          .select('total_reviews')
          .eq('id', salonId)
          .single();

      return (response['total_reviews'] as int?) ?? 0;
    } catch (e) {
      print('Error getting salon review count: $e');
      return 0;
    }
  }
}
