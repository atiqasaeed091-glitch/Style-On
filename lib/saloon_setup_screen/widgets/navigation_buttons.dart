import 'package:flutter/material.dart';

class NavigationButtons extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback? onNext;
  final bool isLoading;
  final String? nextButtonText;

  const NavigationButtons({
    super.key,
    required this.onBack,
    required this.onNext,
    this.isLoading = false,
    this.nextButtonText,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Back button
        IconButton(
          onPressed: onBack,
          icon: Icon(
            Icons.arrow_back,
            color: Colors.grey.shade400,
          ),
        ),
        
        // Next button
        ElevatedButton(
          onPressed: isLoading ? null : onNext,
          style: ElevatedButton.styleFrom(
            backgroundColor: onNext != null ? const Color(0xFF8B3A62) : Colors.grey.shade400,
            disabledBackgroundColor: Colors.grey.shade400,
            padding: const EdgeInsets.symmetric(
              horizontal: 50,
              vertical: 18,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: 0,
          ),
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  nextButtonText ?? 'Next',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ],
    );
  }
}
