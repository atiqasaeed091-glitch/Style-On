import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/services/notification/fcm_service.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Get current user
  User? get currentUser => _supabase.auth.currentUser;

  // Sign up with email and password - sends OTP to email
  Future<Map<String, dynamic>> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Sign up user with email and password
      final AuthResponse response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
        },
      );

      if (response.user != null) {
        // Send OTP for email verification
        try {
          await _supabase.auth.signInWithOtp(
            email: email,
          );
          print('✅ OTP sent to $email');
        } catch (otpError) {
          print('⚠️ OTP send error: $otpError');
        }

        return {
          'success': true,
          'message': 'Please check your email for the verification code.',
          'user': response.user,
        };
      } else {
        return {
          'success': false,
          'message': 'Failed to create account. Please try again.',
        };
      }
    } on AuthException catch (e) {
      String message = 'An error occurred';
      
      if (e.message.contains('already registered')) {
        message = 'An account already exists with this email.';
      } else if (e.message.contains('Invalid email')) {
        message = 'The email address is not valid.';
      } else if (e.message.contains('Password')) {
        message = 'Password must be at least 6 characters.';
      } else {
        message = e.message;
      }

      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      print('Unexpected error during signup: $e');
      return {
        'success': false,
        'message': 'An unexpected error occurred. Please try again.',
      };
    }
  }

  // Verify email with OTP code
  Future<Map<String, dynamic>> verifyEmailOTP({
    required String email,
    required String otp,
  }) async {
    try {
      final AuthResponse response = await _supabase.auth.verifyOTP(
        email: email,
        token: otp,
        type: OtpType.email,
      );

      if (response.user != null) {
        // Don't save user data here - it will be saved in UsernameScreen after name is collected
        print('✅ OTP verified successfully for: $email');
        
        return {
          'success': true,
          'message': 'Email verified successfully!',
          'user': response.user,
        };
      } else {
        return {
          'success': false,
          'message': 'Invalid verification code.',
        };
      }
    } on AuthException catch (e) {
      return {
        'success': false,
        'message': e.message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to verify code. Please try again.',
      };
    }
  }

  // Resend OTP to email
  Future<Map<String, dynamic>> resendOTP(String email) async {
    try {
      await _supabase.auth.signInWithOtp(
        email: email,
      );

      return {
        'success': true,
        'message': 'Verification code sent successfully!',
      };
    } on AuthException catch (e) {
      return {
        'success': false,
        'message': e.message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to resend verification code.',
      };
    }
  }

  // Verify OTP (backward compatibility wrapper)
  Future<Map<String, dynamic>> verifyOTP({
    required String email,
    required String otp,
  }) async {
    return verifyEmailOTP(email: email, otp: otp);
  }

  // Sign in with email and password
  Future<Map<String, dynamic>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final AuthResponse response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        // Initialize FCM to generate and save token for this user
        try {
          print('🔔 [Auth] Refreshing FCM token after email login...');
          await FCMService().refreshToken();
        } catch (e) {
          print('⚠️ [Auth] FCM token refresh failed: $e');
        }
        
        return {
          'success': true,
          'message': 'Login successful!',
          'user': response.user,
        };
      } else {
        return {
          'success': false,
          'message': 'Login failed. Please try again.',
        };
      }
    } on AuthException catch (e) {
      String message = 'An error occurred';
      
      if (e.message.contains('Invalid login credentials')) {
        message = 'Invalid email or password.';
      } else if (e.message.contains('Email not confirmed')) {
        message = 'Please verify your email before logging in.';
      } else {
        message = e.message;
      }

      return {
        'success': false,
        'message': message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'An unexpected error occurred. Please try again.',
      };
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      print('🚪 Starting sign out process...');
      
      // Delete FCM token before signing out
      print('🗑️ Deleting FCM token...');
      await FCMService().deleteFCMToken();
      
      // Sign out from Supabase (this handles all auth providers including Google)
      print('📤 Signing out from Supabase...');
      await _supabase.auth.signOut();
      print('✅ Sign out complete');
    } catch (e) {
      print('❌ Sign out error: $e');
      rethrow;
    }
  }

  // Get user data from database
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', uid)
          .single();
      return response;
    } catch (e) {
      return null;
    }
  }

  // Update user data
  Future<bool> updateUserData(String uid, Map<String, dynamic> data) async {
    try {
      await _supabase
          .from('users')
          .update(data)
          .eq('id', uid);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Reset password - sends OTP to email
  Future<Map<String, dynamic>> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      return {
        'success': true,
        'message': 'Password reset link sent to your email!',
      };
    } on AuthException catch (e) {
      return {
        'success': false,
        'message': e.message,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to send password reset email.',
      };
    }
  }
}
