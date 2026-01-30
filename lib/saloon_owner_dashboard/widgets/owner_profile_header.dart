import 'package:flutter/material.dart';
import 'package:myapp/saloon_owner_dashboard/change_password_screen.dart';
import 'package:myapp/services/salon/salon_service.dart';
import 'package:myapp/models/salon_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OwnerProfileHeader extends StatefulWidget {
  const OwnerProfileHeader({super.key});

  @override
  State<OwnerProfileHeader> createState() => _OwnerProfileHeaderState();
}

class _OwnerProfileHeaderState extends State<OwnerProfileHeader> {
  final SalonService _salonService = SalonService();
  SalonModel? _salon;
  bool _isLoading = true;
  bool _isGoogleUser = false;

  @override
  void initState() {
    super.initState();
    _loadSalonData();
    _checkAuthProvider();
  }

  Future<void> _checkAuthProvider() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        final providers = user.appMetadata['providers'] as List?;
        final isGoogle = providers?.contains('google') ?? false;
        
        if (mounted) {
          setState(() {
            _isGoogleUser = isGoogle;
          });
        }
      }
    } catch (e) {
      print('❌ [OwnerProfileHeader] Error checking auth provider: $e');
    }
  }

  Future<void> _loadSalonData() async {
    print('\n🔍 [OwnerProfileHeader] ========== LOAD SALON DATA START ==========');
    try {
      print('   Fetching current user salon...');
      final salon = await _salonService.getCurrentUserSalon();
      
      if (salon != null) {
        print('✅ [OwnerProfileHeader] Salon loaded successfully');
        print('   Salon ID: ${salon.id}');
        print('   Salon Name: ${salon.name}');
        print('   Salon Image URL: ${salon.salonImageUrl ?? "No image"}');
        print('   Address: ${salon.address}');
        print('   Average Rating: ${salon.averageRating}');
        print('   Total Reviews: ${salon.totalReviews}');
      } else {
        print('⚠️ [OwnerProfileHeader] No salon found for current user');
      }
      
      if (mounted) {
        setState(() {
          _salon = salon;
          _isLoading = false;
        });
      }
      print('========== LOAD SALON DATA END ==========\n');
    } catch (e, stackTrace) {
      print('❌ [OwnerProfileHeader] Error loading salon data: $e');
      print('   Stack trace: $stackTrace');
      print('========== LOAD SALON DATA END (ERROR) ==========\n');
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[200],
            ),
            child: const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B3A62)),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 20,
                  width: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final salonTagline = _salon?.tagline ?? 'Welcome to my salon';
    final salonImageUrl = _salon?.salonImageUrl;

    return Row(
      children: [
        // Profile Image
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF8B3A62),
              width: 2,
            ),
          ),
          child: ClipOval(
            child: salonImageUrl != null && salonImageUrl.isNotEmpty
                ? Image.network(
                    salonImageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Colors.grey[200],
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B3A62)),
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      print('⚠️ [OwnerProfileHeader] Failed to load salon image: $error');
                      return Container(
                        color: Colors.grey[300],
                        child: const Icon(
                          Icons.store,
                          size: 40,
                          color: Colors.grey,
                        ),
                      );
                    },
                  )
                : Image.asset(
                    'assets/images/barber1.jpeg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[300],
                        child: const Icon(
                          Icons.store,
                          size: 40,
                          color: Colors.grey,
                        ),
                      );
                    },
                  ),
          ),
        ),
        const SizedBox(width: 16),
        
        // Salon Tagline and Edit Button
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                salonTagline,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        
        // Edit Button (hides for Google users)
        if (!_isGoogleUser) ...[
          GestureDetector(
            onTap: () {
              print('📝 [OwnerProfileHeader] Edit button tapped - navigating to change password');
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ChangePasswordScreen(),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF8B3A62),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Edit',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: Color(0xFF8B3A62),
          ),
        ],
      ],
    );
  }
}
