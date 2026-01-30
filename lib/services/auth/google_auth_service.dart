import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/services/notification/fcm_service.dart';

class GoogleAuthService {
  // Singleton pattern
  static final GoogleAuthService _instance = GoogleAuthService._internal();
  factory GoogleAuthService() => _instance;
  GoogleAuthService._internal();
  
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    // Add Web Client ID to get ID token for Supabase Auth
    serverClientId: '299991509662-qpo51nraoqhlq0ismero8mn0o7dprlkv.apps.googleusercontent.com',
  );
  
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Sign in with Google (creates authenticated Supabase session)
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      print('🔐 [GoogleAuth] Starting Google Sign-In...');

      // Trigger Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        print('❌ [GoogleAuth] User cancelled sign-in');
        return {
          'success': false,
          'message': 'Sign-in cancelled',
        };
      }

      print('✅ [GoogleAuth] Google user signed in: ${googleUser.email}');

      // Get Google Auth credentials
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;
      final String? accessToken = googleAuth.accessToken;

      if (idToken == null) {
        print('❌ [GoogleAuth] No ID token found');
        return {
          'success': false,
          'message': 'Failed to get Google credentials',
        };
      }

      print('🔑 [GoogleAuth] Signing in to Supabase Auth...');

      // Sign in to Supabase with Google ID token
      final AuthResponse response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      if (response.user == null) {
        print('❌ [GoogleAuth] Supabase sign-in failed');
        return {
          'success': false,
          'message': 'Failed to authenticate with Supabase',
        };
      }

      final user = response.user!;
      print('✅ [GoogleAuth] Authenticated! User ID: ${user.id}');

      // Create/update user profile in database
      await _supabase.rpc('create_google_user', params: {
        'p_user_id': user.id,
        'p_email': user.email ?? googleUser.email,
        'p_name': user.userMetadata?['full_name'] ?? 
                  user.userMetadata?['name'] ?? 
                  googleUser.displayName ?? 
                  'User',
        'p_profile_image_url': user.userMetadata?['avatar_url'] ?? 
                              user.userMetadata?['picture'] ?? 
                              googleUser.photoUrl,
      });

      print('✅ [GoogleAuth] User profile created/updated');

    // Initialize FCM to generate and save token for this user
    try {
      print('🔔 [GoogleAuth] Refreshing FCM token after Google login...');
      await FCMService().refreshToken();
    } catch (e) {
      print('⚠️ [GoogleAuth] FCM token refresh failed: $e');
    }

      return {
        'success': true,
        'message': 'Signed in successfully',
        'userId': user.id,
        'email': user.email,
        'name': user.userMetadata?['name'] ?? googleUser.displayName,
        'photoUrl': user.userMetadata?['picture'] ?? googleUser.photoUrl,
      };
    } catch (e) {
      print('❌ [GoogleAuth] Error: $e');
      print('⚠️  Make sure you configured the Web OAuth client in Supabase!');
      print('⚠️  See GOOGLE_WEB_OAUTH_SETUP.md for instructions');
      return {
        'success': false,
        'message': 'Sign-in failed. Please configure Web OAuth client.',
      };
    }
  }

  /// Generate a consistent UUID from email using SHA-256
  String _generateUuidFromEmail(String email) {
    // Create SHA-256 hash of email
    final bytes = utf8.encode(email);
    final hash = sha256.convert(bytes);
    final hashString = hash.toString();
    
    // Format as UUID (8-4-4-4-12)
    return '${hashString.substring(0, 8)}-'
           '${hashString.substring(8, 12)}-'
           '${hashString.substring(12, 16)}-'
           '${hashString.substring(16, 20)}-'
           '${hashString.substring(20, 32)}';
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _supabase.auth.signOut();
      print('✅ [GoogleAuth] Signed out successfully');
    } catch (e) {
      print('❌ [GoogleAuth] Error signing out: $e');
    }
  }

  /// Check if user is signed in
  Future<bool> isSignedIn() async {
    return await _googleSignIn.isSignedIn();
  }

  /// Get current Google user
  GoogleSignInAccount? get currentUser => _googleSignIn.currentUser;
  
  /// Get user from database by email
  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    try {
      print('🔍 [GoogleAuth] Querying database for email: $email');
      
      // Use RPC function to bypass RLS
      final result = await _supabase.rpc('get_user_by_email', params: {
        'p_email': email,
      });
      
      print('🔍 [GoogleAuth] Query result: $result');
      
      // RPC returns a list, get first item
      if (result != null && result is List && result.isNotEmpty) {
        return result[0] as Map<String, dynamic>;
      }
      
      return null;
    } catch (e) {
      print('❌ [GoogleAuth] Error getting user: $e');
      return null;
    }
  }
}
