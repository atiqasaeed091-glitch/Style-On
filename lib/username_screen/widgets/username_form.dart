import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/bottom_nav_bar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UsernameForm extends StatefulWidget {
  const UsernameForm({super.key});

  @override
  State<UsernameForm> createState() => _UsernameFormState();
}

class _UsernameFormState extends State<UsernameForm> {
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    final name = _nameController.text.trim();
    
    if (name.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your name',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      
      if (user != null) {
        // Create/update user data in database with upsert
        final userData = {
          'id': user.id,
          'name': name,
          'email': user.email!,
          'user_role': 'customer',
          'is_salon_owner': false,
        };
        
        print('🔍 Saving user profile with name: $userData');
        
        await Supabase.instance.client
            .from('users')
            .upsert(userData, onConflict: 'id');
           
        print('✅ User profile saved successfully');

        // Navigate to home
        Get.offAll(() => const BottomNavBar());
      }
    } catch (e) {
      setState(() => _isLoading = false);
      print('❌ Error saving user profile: $e');
      Get.snackbar(
        'Error',
        'Failed to save name. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Create Username',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'You can always change it later.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
        ),
        const SizedBox(height: 40),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade200,
            prefixIcon: const Icon(Icons.person, color: Colors.grey),
            hintText: 'Enter your name',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 30),
        ElevatedButton(
          onPressed: _isLoading ? null : _saveName,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFAD1457),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            padding: const EdgeInsets.symmetric(vertical: 15),
            minimumSize: const Size(double.infinity, 50),
            elevation: 5,
            shadowColor: Colors.black.withOpacity(0.2),
          ),
          child: _isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  'Confirm',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
        ),
      ],
    );
  }
}
