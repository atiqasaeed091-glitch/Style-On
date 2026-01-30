import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/models/cart_item.dart';
import 'package:myapp/providers/cart_provider.dart';

class PackagesSection extends StatelessWidget {
  final List<Map<String, dynamic>> packages;

  const PackagesSection({super.key, required this.packages});

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find();

    // Handle empty packages case
    if (packages.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Packages',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.grey, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No packages available at the moment',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Packages',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 20),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: packages.length,
            itemBuilder: (context, index) {
              final package = packages[index];
              final cartItem = CartItem(
                title: package['title'],
                price: package['price'],
              );
              return Obx(() {
                final isSelected = cartController.isItemInCart(cartItem);
                return _buildPackageItem(
                  image: package['image'],
                  title: package['title'],
                  price: package['price'],
                  duration: package['duration'],
                  isSelected: isSelected,
                  onTap: () => cartController.toggleItem(cartItem),
                );
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPackageItem({
    required String image,
    required String title,
    required double price,
    required String duration,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: image.startsWith('http')
                ? Image.network(
                    image,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[300],
                      child: const Icon(
                        Icons.card_giftcard,
                        color: Colors.grey,
                        size: 32,
                      ),
                    ),
                  )
                : Image.asset(
                    image,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[300],
                      child: const Icon(
                        Icons.card_giftcard,
                        color: Colors.grey,
                        size: 32,
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 36,
                      child: ElevatedButton.icon(
                        onPressed: onTap,
                        icon: Icon(
                          isSelected ? Icons.check : Icons.add,
                          size: 16,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFFE91E63),
                        ),
                        label: Text(
                          isSelected ? 'Selected' : 'Select',
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFFE91E63),
                            fontSize: 13,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSelected
                              ? const Color(0xFF6D214F)
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: Colors.pink.shade100,
                              width: 1,
                            ),
                          ),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'Rs ${price.toStringAsFixed(0)}',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 5),
                Text(duration, style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
