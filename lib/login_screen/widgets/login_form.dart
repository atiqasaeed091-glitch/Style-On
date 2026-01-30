import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/controllers/auth_controller.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.put(AuthController());

    return Form(
      key: authController.loginFormKey,
      child: Column(
        children: [
          TextFormField(
            controller: authController.emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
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
          const SizedBox(height: 30),
          Obx(() => ElevatedButton(
                onPressed: authController.isLoading.value
                    ? null
                    : () => authController.signIn(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFAD1457),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 15),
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
                    : const Text('Log In',
                        style: TextStyle(color: Colors.white, fontSize: 18)),
              )),
        ],
      ),
    );
  }
}
