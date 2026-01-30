
import 'package:flutter/material.dart';
import 'package:myapp/services/favorites/favorites_service.dart';

class SaloonHeader extends StatefulWidget {
  final Map<String, dynamic>? salonDetails;

  const SaloonHeader({super.key, this.salonDetails});

  @override
  State<SaloonHeader> createState() => _SaloonHeaderState();
}

class _SaloonHeaderState extends State<SaloonHeader> {
  final FavoritesService _favoritesService = FavoritesService();
  bool _isFavorite = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  Future<void> _checkFavoriteStatus() async {
    final salonId = widget.salonDetails?['id'] as String?;
    if (salonId != null) {
      final isFav = await _favoritesService.isFavorite(salonId);
      if (mounted) {
        setState(() {
          _isFavorite = isFav;
        });
      }
    }
  }

  Future<void> _toggleFavorite() async {
    final salonId = widget.salonDetails?['id'] as String?;
    if (salonId == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final newStatus = await _favoritesService.toggleFavorite(salonId);
      if (mounted) {
        setState(() {
          _isFavorite = newStatus;
          _isLoading = false;
        });

        // Show feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newStatus ? 'Added to favorites' : 'Removed from favorites',
            ),
            duration: const Duration(seconds: 1),
            backgroundColor: newStatus ? Colors.green : Colors.grey,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.salonDetails?['name'] ?? 'Unknown Salon';
    final tagline = widget.salonDetails?['tagline'];
    final location = widget.salonDetails?['address'] ?? widget.salonDetails?['city'] ?? 'Unknown Location';
    final rating = (widget.salonDetails?['average_rating'] as num?)?.toDouble() ?? 0.0;
    // Check both 'review_count' and 'total_reviews' for compatibility
    final reviewCount = widget.salonDetails?['review_count'] ?? widget.salonDetails?['total_reviews'] ?? 0;
    final imagePath = widget.salonDetails?['salon_image_url'] ?? 'assets/images/barber2.jpeg';

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              height: 150,
              color: Colors.white,
            ),
            Positioned(
              top: 40,
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
            // Favorite button in top right corner
            Positioned(
              top: 40,
              right: 10,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                          ),
                        )
                      : Icon(
                          _isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: _isFavorite ? Colors.red : Colors.grey,
                          size: 28,
                        ),
                  onPressed: _isLoading ? null : _toggleFavorite,
                ),
              ),
            ),
            Positioned(
              top: 80,
              child: CircleAvatar(
                radius: 50,
                backgroundImage: imagePath.startsWith('http') 
                    ? NetworkImage(imagePath) as ImageProvider
                    : AssetImage(imagePath),
                onBackgroundImageError: (_, __) {},
                child: imagePath.startsWith('http') 
                    ? null 
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 60),
        Text(
          (tagline != null && tagline.isNotEmpty) ? tagline : name,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_on, color: Colors.grey, size: 16),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                location, 
                style: const TextStyle(color: Colors.grey),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.star, color: Colors.amber, size: 16),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                '${rating.toStringAsFixed(1)} ($reviewCount review${reviewCount != 1 ? 's' : ''})', 
                style: const TextStyle(color: Colors.grey),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
