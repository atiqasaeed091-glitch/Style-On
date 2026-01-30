import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myapp/models/cart_item.dart';
import 'package:myapp/providers/cart_provider.dart';

class ServicesSection extends StatefulWidget {
  final List<Map<String, dynamic>> services;

  const ServicesSection({super.key, required this.services});

  @override
  _ServicesSectionState createState() => _ServicesSectionState();
}

class _ServicesSectionState extends State<ServicesSection> {
  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.find();

    // Handle empty services case
    if (widget.services.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Services',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
                      'No services available at the moment',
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
            'Services',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.services.length,
            itemBuilder: (context, index) {
              final service = widget.services[index];
              final cartItem = CartItem(
                title: service['name'],
                price: service['price'],
              );
              return Obx(() {
                final isSelected = cartController.isItemInCart(cartItem);
                return _buildServiceItem(
                  image: service['image'],
                  name: service['name'],
                  price: service['price'],
                  duration: service['duration'],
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

  Widget _buildServiceItem({
    required String image,
    required String name,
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
                        Icons.content_cut,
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
                        Icons.content_cut,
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
                        name,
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
                Text(
                  'Typically takes: $duration',
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
