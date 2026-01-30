import 'package:flutter/material.dart';
import 'package:myapp/services/review/review_service.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/models/review_model.dart';
import 'package:intl/intl.dart';

class ReviewsSection extends StatefulWidget {
  final String? salonId;
  
  const ReviewsSection({super.key, this.salonId});

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  final ReviewService _reviewService = ReviewService();
  final UserService _userService = UserService();
  
  List<Map<String, dynamic>> _reviews = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.salonId != null) {
      _loadReviews();
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadReviews() async {
    if (widget.salonId == null) return;
    
    setState(() => _isLoading = true);
    
    try {
      // Fetch reviews for this salon
      final reviewModels = await _reviewService.getSalonReviews(widget.salonId!);
      
      // Fetch customer details for each review
      List<Map<String, dynamic>> reviewsWithDetails = [];
      for (var reviewModel in reviewModels) {
        String customerName = 'Anonymous';
        String? customerImage;
        
        try {
          final userProfile = await _userService.getUserProfile(reviewModel.customerId);
          if (userProfile != null && userProfile.name != null) {
            customerName = userProfile.name!;
            customerImage = userProfile.profileImageUrl;
          }
        } catch (e) {
          print('Error fetching customer profile: $e');
        }

        reviewsWithDetails.add({
          'name': customerName,
          'image': customerImage,
          'rating': reviewModel.rating,
          'date': reviewModel.createdAt,
          'comment': reviewModel.comment ?? '',
          'reply': reviewModel.reply,
        });
      }

      if (mounted) {
        setState(() {
          _reviews = reviewsWithDetails;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading reviews: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(40.0),
        child: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF8B3A62),
          ),
        ),
      );
    }

    if (_reviews.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(40.0),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.rate_review_outlined,
                size: 60,
                color: Colors.grey[300],
              ),
              const SizedBox(height: 16),
              Text(
                'No reviews yet',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey[400],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Be the first to review this salon!',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[400],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Customer Reviews',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              Text(
                '${_reviews.length} review${_reviews.length != 1 ? 's' : ''}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ..._reviews.map((review) => Column(
            children: [
              const Divider(thickness: 1),
              const SizedBox(height: 20),
              _buildReviewItem(
                name: review['name'],
                image: review['image'],
                rating: review['rating'],
                date: _formatDate(review['date']),
                comment: review['comment'],
                reply: review['reply'],
              ),
              const SizedBox(height: 20),
            ],
          )).toList(),
        ],
      ),
    );
  }

  Widget _buildReviewItem({
    required String name,
    String? image,
    required int rating,
    required String date,
    required String comment,
    String? reply,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundImage: image != null &&
                      image.isNotEmpty &&
                      (image.startsWith('http://') || image.startsWith('https://'))
                  ? NetworkImage(image) as ImageProvider
                  : null,
              backgroundColor: const Color(0xFFB2DFDB),
              child: image == null || image.isEmpty
                  ? const Icon(Icons.person, color: Color(0xFF004D40), size: 30)
                  : null,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    date,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            ...List.generate(
              5,
              (index) => Icon(
                index < rating ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 20,
              ),
            ),
          ],
        ),
        if (comment.isNotEmpty) ...[
          const SizedBox(height: 15),
          Text(
            comment,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 16,
              height: 1.4,
            ),
          ),
        ],
        if (reply != null && reply.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF8B3A62).withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFF8B3A62).withOpacity(0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.store,
                      size: 16,
                      color: Color(0xFF8B3A62),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Salon Reply',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF8B3A62),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  reply,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[800],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
