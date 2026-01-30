import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/controllers/auth_controller.dart';

class SignUpForm extends StatelessWidget {
  const SignUpForm({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.put(AuthController());

    return Form(
      key: authController.signUpFormKey,
      child: Column(
        children: [
          TextFormField(
            controller: authController.emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Enter your email',
              labelStyle: TextStyle(color: Colors.grey),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFFAD1457)),
              ),
            ),
            validator: authController.validateEmail,
          ),
          const SizedBox(height: 20),
          Obx(() => TextFormField(
                controller: authController.passwordController,
                obscureText: authController.obscurePassword.value,
                onChanged: (value) {
                  authController.checkPasswordStrength(value);
                },
                decoration: InputDecoration(
                  labelText: 'Password',
                  labelStyle: const TextStyle(color: Colors.grey),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFAD1457)),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      authController.obscurePassword.value
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: authController.togglePasswordVisibility,
                  ),
                ),
                validator: authController.validatePassword,
              )),
          const SizedBox(height: 10),
          // Password strength indicator
          Obx(() => authController.passwordStrengthText.value.isNotEmpty
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: authController.passwordStrength.value,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              authController.passwordStrengthColor.value,
                            ),
                            minHeight: 4,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          authController.passwordStrengthText.value,
                          style: TextStyle(
                            color: authController.passwordStrengthColor.value,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Obx(() => _buildPasswordRequirement(
                      'At least 8 characters',
                      authController.hasMinLength.value,
                    )),
                    Obx(() => _buildPasswordRequirement(
                      'Contains uppercase letter',
                      authController.hasUppercase.value,
                    )),
                    Obx(() => _buildPasswordRequirement(
                      'Contains lowercase letter',
                      authController.hasLowercase.value,
                    )),
                    Obx(() => _buildPasswordRequirement(
                      'Contains number',
                      authController.hasNumber.value,
                    )),
                    Obx(() => _buildPasswordRequirement(
                      'Contains special character',
                      authController.hasSpecialChar.value,
                    )),
                  ],
                )
              : const SizedBox.shrink()),
          const SizedBox(height: 10),
          Obx(() => TextFormField(
                controller: authController.confirmPasswordController,
                obscureText: authController.obscureConfirmPassword.value,
                decoration: InputDecoration(
                  labelText: 'Confirm Password',
                  labelStyle: const TextStyle(color: Colors.grey),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFFAD1457)),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      authController.obscureConfirmPassword.value
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: authController.toggleConfirmPasswordVisibility,
                  ),
                ),
                validator: authController.validateConfirmPassword,
              )),
          const SizedBox(height: 20),
          Obx(() => Row(
                children: [
                  Checkbox(
                    value: authController.termsAccepted.value,
                    onChanged: (value) {
                      if (value == true) {
                        authController.showTermsDialog();
                      } else {
                        authController.toggleTermsAccepted();
                      }
                    },
                    activeColor: const Color(0xFFAD1457),
                  ),
                  GestureDetector(
                    onTap: () => authController.showTermsDialog(),
                    child: const Text(
                      'Terms and Conditions',
                      style: TextStyle(
                        color: Color(0xFFAD1457),
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              )),
          const SizedBox(height: 20),
          Obx(() => SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: authController.isLoading.value
                      ? null
                      : () => authController.signUp(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFAD1457),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    elevation: 5,
                    shadowColor: Colors.black.withOpacity(0.2),
                  ),
                  child: authController.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Sign Up',
                          style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
              )),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Already have an account?"),
              TextButton(
                onPressed: () {
                  Get.back();
                },
                child: const Text(
                  'Log in',
                  style: TextStyle(color: Color(0xFFAD1457)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordRequirement(String text, bool isMet) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(
            isMet ? Icons.check_circle : Icons.cancel,
            size: 16,
            color: isMet ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: isMet ? Colors.green : Colors.red,
            ),
          ),
        ],
      ),
    );
  }
}
