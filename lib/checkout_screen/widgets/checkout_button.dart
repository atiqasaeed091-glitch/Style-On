
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/checkout_screen/final_checkout_screen.dart';
import 'package:myapp/providers/cart_provider.dart';

class CheckoutButton extends StatelessWidget {
  final String salonId;
  final String selectedDate;
  final String selectedTime;
  final String serviceType;
  
  const CheckoutButton({
    super.key,
    required this.salonId,
    required this.selectedDate,
    required this.selectedTime,
    required this.serviceType,
  });

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
       decoration: const BoxDecoration(
        color: Color(0xFF6D214F),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            spreadRadius: 5,
          )
        ]
      ),
      child: Obx(() {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Rs ${cartController.totalPrice.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'plus taxes',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: () {
                Get.to(
                  () => FinalCheckoutScreen(
                    salonId: salonId,
                    selectedDate: selectedDate,
                    selectedTime: selectedTime,
                    serviceType: serviceType,
                  ),
                  transition: Transition.rightToLeft,
                  duration: const Duration(milliseconds: 300),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF6D214F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              child: const Text(
                'Continue',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
