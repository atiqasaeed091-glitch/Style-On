import 'package:flutter/material.dart';
import 'package:myapp/services/salon/salon_service.dart';
import 'package:myapp/models/salon_model.dart';

class UpdatePhoneNumberScreen extends StatefulWidget {
  const UpdatePhoneNumberScreen({super.key});

  @override
  State<UpdatePhoneNumberScreen> createState() => _UpdatePhoneNumberScreenState();
}

class _UpdatePhoneNumberScreenState extends State<UpdatePhoneNumberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final SalonService _salonService = SalonService();
  
  SalonModel? _salon;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSalonData();
  }

  Future<void> _loadSalonData() async {
    print('\n📞 [UpdatePhoneNumberScreen] ========== LOAD SALON DATA START ==========');
    try {
      final salon = await _salonService.getCurrentUserSalon();
      
      if (salon != null) {
        print('✅ [UpdatePhoneNumberScreen] Salon loaded successfully');
        print('   Salon ID: ${salon.id}');
        print('   Current phone: ${salon.phoneNumber ?? "Not set"}');
        
        if (mounted) {
          setState(() {
            _salon = salon;
            _phoneController.text = salon.phoneNumber ?? '';
            _isLoading = false;
          });
        }
      } else {
        print('ℹ️ [UpdatePhoneNumberScreen] No salon found yet (probably during initial setup)');
        print('   User can still enter phone number - it will be saved during salon creation');
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
      print('========== LOAD SALON DATA END ==========\n');
    } catch (e) {
      print('❌ [UpdatePhoneNumberScreen] Error loading salon data: $e');
      print('========== LOAD SALON DATA END (ERROR) ==========\n');
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _updatePhoneNumber() async {
    if (_formKey.currentState!.validate()) {
      // If no salon exists, create a minimal one first
      if (_salon == null) {
        print('ℹ️ [UpdatePhoneNumberScreen] No salon found - creating minimal salon entry first');
        
        setState(() {
          _isSaving = true;
        });
        
        try {
          // Create minimal salon
          final result = await _salonService.createSalon(
            name: 'My Salon',
            address: 'Location pending',
            latitude: null,
            longitude: null,
            phoneNumber: _phoneController.text.trim(),
          );
          
          if (result['success'] == true && result['salon'] != null) {
            _salon = result['salon'];
            print('✅ Minimal salon created with phone number');
            
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Phone number saved successfully'),
                  backgroundColor: Color(0xFF8B3A62),
                  duration: Duration(seconds: 2),
                ),
              );
              Navigator.pop(context, true);
            }
          } else {
            print('❌ Failed to create salon');
            if (mounted) {
              setState(() {
                _isSaving = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Failed to save phone number. Please try again.'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        } catch (e) {
          print('❌ Error creating salon: $e');
          if (mounted) {
            setState(() {
              _isSaving = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
        return;
      }

      setState(() {
        _isSaving = true;
      });

      print('\n💾 [UpdatePhoneNumberScreen] ========== SAVE PHONE NUMBER START ==========');
      print('   Salon ID: ${_salon!.id}');
      print('   New phone: ${_phoneController.text}');

      try {
        final success = await _salonService.updateSalon(
          _salon!.id,
          {'phone_number': _phoneController.text.trim()},
        );

        if (success) {
          print('✅ [UpdatePhoneNumberScreen] Phone number updated successfully');
          print('========== SAVE PHONE NUMBER END ==========\n');
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Phone number updated successfully'),
                backgroundColor: Color(0xFF8B3A62),
                duration: Duration(seconds: 2),
              ),
            );
            Navigator.pop(context, true);
          }
        } else {
          print('❌ [UpdatePhoneNumberScreen] Failed to update phone number');
          print('========== SAVE PHONE NUMBER END (FAILED) ==========\n');
          
          if (mounted) {
            setState(() {
              _isSaving = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to update phone number. Please try again.'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        print('❌ [UpdatePhoneNumberScreen] Error updating phone number: $e');
        print('========== SAVE PHONE NUMBER END (ERROR) ==========\n');
        
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Update Phone Number',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF8B3A62)),
              ),
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      
                      const Text(
                        'Update Your Phone Number',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      
                      const SizedBox(height: 8),
                      
                      const Text(
                        'Keep your contact information up to date',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Phone Number
                      const Text(
                        'Phone Number',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                       const SizedBox(height: 8),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        enabled: !_isSaving,
                        decoration: InputDecoration(
                          hintText: '+923XXXXXXXXX',
                          helperText: 'Format: +92 followed by 10 digits (e.g. +923001234567)',
                          helperStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                          prefixIcon: const Icon(
                            Icons.phone_outlined,
                            color: Color(0xFF8B3A62),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFF8B3A62), width: 2),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter phone number';
                          }
                          
                          // Remove any spaces or dashes
                          final cleanedValue = value.replaceAll(RegExp(r'[\s\-]'), '');
                          
                          // Check if it starts with +92
                          if (!cleanedValue.startsWith('+92')) {
                            return 'Phone number must start with +92 (Pakistan)';
                          }
                          
                          // Check total length (should be +92 + 10 digits = 13 characters)
                          if (cleanedValue.length != 13) {
                            return 'Invalid Pakistan phone number (should be +92 + 10 digits)';
                          }
                          
                          // Check if the remaining part after +92 are all digits
                          final digitsAfterCode = cleanedValue.substring(3);
                          if (!RegExp(r'^\d{10}$').hasMatch(digitsAfterCode)) {
                            return 'Phone number must contain only digits after +92';
                          }
                          
                          // Check if mobile number (should start with 3 after +92)
                          if (!digitsAfterCode.startsWith('3')) {
                            return 'Invalid Pakistan mobile number (should start with 3)';
                          }
                          
                          return null;
                        },
                      ),
                
                const SizedBox(height: 16),
                
                // Info text
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.blue[700],
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Enter a valid Pakistan mobile number (e.g., +923001234567)',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.blue[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const Spacer(),
                
                // Update Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _updatePhoneNumber,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B3A62),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text(
                            'Update Phone Number',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                
                const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
