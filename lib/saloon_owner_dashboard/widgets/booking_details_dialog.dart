import 'package:flutter/material.dart';
import 'package:myapp/models/booking_model.dart';
import 'package:myapp/services/booking/booking_service.dart';
import 'package:myapp/services/salon/salon_service.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/services/chat/chat_service.dart';
import 'package:myapp/saloon_owner_dashboard/widgets/owner_chat_screen.dart';
import 'package:intl/intl.dart';

class BookingDetailsDialog extends StatefulWidget {
  final BookingModel booking;

  const BookingDetailsDialog({
    super.key,
    required this.booking,
  });

  @override
  State<BookingDetailsDialog> createState() => _BookingDetailsDialogState();
}

class _BookingDetailsDialogState extends State<BookingDetailsDialog> {
  final BookingService _bookingService = BookingService();
  List<BookingServiceModel> _services = [];
  bool _isLoadingServices = true;

  @override
  void initState() {
    super.initState();
    _loadBookingServices();
  }

  Future<void> _loadBookingServices() async {
    try {
      final services = await _bookingService.getBookingServices(widget.booking.id);
      if (mounted) {
        setState(() {
          _services = services;
          _isLoadingServices = false;
        });
      }
    } catch (e) {
      print('Error loading booking services: $e');
      if (mounted) {
        setState(() => _isLoadingServices = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _getStatusColor(widget.booking.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getStatusIcon(widget.booking.status),
                      color: _getStatusColor(widget.booking.status),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Booking Details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '#${widget.booking.id.substring(0, 8).toUpperCase()}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(widget.booking.status),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getStatusText(widget.booking.status),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Information Card
                    _buildCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCardTitle('Customer Information'),
                          const SizedBox(height: 16),
                          _buildInfoTile(
                            Icons.person_outline,
                            'Customer Name',
                            widget.booking.customerName ?? 'Unknown',
                          ),
                          _buildDivider(),
                          _buildInfoTile(
                            Icons.calendar_today_outlined,
                            'Booking Date',
                            DateFormat('EEEE, dd MMMM yyyy').format(widget.booking.bookingDate),
                          ),
                          _buildDivider(),
                          _buildInfoTile(
                            Icons.access_time_outlined,
                            'Time',
                            _formatTime(widget.booking.bookingTime),
                          ),
                          _buildDivider(),
                          _buildInfoTile(
                            Icons.location_on_outlined,
                            'Service Type',
                            widget.booking.serviceType == 'in_salon' ? 'In Salon' : 'At Home Service',
                          ),
                        ],
                      ),
                    ),

                    // Location Details (for at_home services)
                    if (widget.booking.serviceType == 'at_home') ...[
                      const SizedBox(height: 12),
                      _buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCardTitle('Service Location'),
                            const SizedBox(height: 16),
                            _buildInfoTile(
                              Icons.home_outlined,
                              'Address',
                              widget.booking.customerAddress ?? 'Not provided',
                            ),
                            if (widget.booking.distanceKm != null) ...[
                              _buildDivider(),
                              _buildInfoTile(
                                Icons.directions_outlined,
                                'Distance',
                                '${widget.booking.distanceKm!.toStringAsFixed(1)} km from salon',
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],

                    // Services Card
                    const SizedBox(height: 12),
                    _buildCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCardTitle('Services Booked'),
                          const SizedBox(height: 16),
                          if (_isLoadingServices)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(20.0),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          else if (_services.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Center(
                                child: Text(
                                  'No services found',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ),
                            )
                          else
                            Column(
                              children: _services.asMap().entries.map((entry) {
                                final index = entry.key;
                                final service = entry.value;
                                return Column(
                                  children: [
                                    if (index > 0) _buildDivider(),
                                    _buildServiceTile(service),
                                  ],
                                );
                              }).toList(),
                            ),
                        ],
                      ),
                    ),

                    // Payment Card
                    const SizedBox(height: 12),
                    _buildCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCardTitle('Payment Information'),
                          const SizedBox(height: 16),
                          _buildInfoTile(
                            Icons.payment_outlined,
                            'Payment Method',
                            _getPaymentMethodText(widget.booking.paymentMethod),
                          ),
                          const SizedBox(height: 16),
                          _buildPricingRow('Subtotal', widget.booking.subtotal),
                          if (widget.booking.taxAmount > 0) ...[
                            const SizedBox(height: 8),
                            _buildPricingRow(
                              'Tax (${widget.booking.taxPercentage}%)',
                              widget.booking.taxAmount,
                            ),
                          ],
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Amount',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Rs ${widget.booking.totalAmount}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFE57373),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Cancellation Details (if cancelled)
                    if (widget.booking.status == 'cancelled') ...[
                      const SizedBox(height: 12),
                      _buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCardTitle('Cancellation Details'),
                            const SizedBox(height: 16),
                            if (widget.booking.cancellationReason != null)
                              _buildInfoTile(
                                Icons.info_outline,
                                'Reason',
                                widget.booking.cancellationReason!,
                              ),
                            if (widget.booking.cancelledAt != null) ...[
                              if (widget.booking.cancellationReason != null) _buildDivider(),
                              _buildInfoTile(
                                Icons.schedule_outlined,
                                'Cancelled On',
                                DateFormat('dd MMM yyyy, hh:mm a')
                                    .format(widget.booking.cancelledAt!),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],

                    // Timeline Card
                    const SizedBox(height: 12),
                    _buildCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCardTitle('Booking Timeline'),
                          const SizedBox(height: 16),
                          _buildInfoTile(
                            Icons.add_circle_outline,
                            'Created',
                            DateFormat('dd MMM yyyy, hh:mm a')
                                .format(widget.booking.createdAt),
                          ),
                          if (widget.booking.completedAt != null) ...[
                            _buildDivider(),
                            _buildInfoTile(
                              Icons.check_circle_outline,
                              'Completed',
                              DateFormat('dd MMM yyyy, hh:mm a')
                                  .format(widget.booking.completedAt!),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Action Buttons
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Close',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        // Store navigator before closing dialog
                        final navigator = Navigator.of(context);
                        final scaffoldMessenger = ScaffoldMessenger.of(context);
                        
                        // Close dialog first
                        navigator.pop();
                        
                        // Get salon information
                        final salonService = SalonService();
                        final userService = UserService();
                        
                        try {
                          final userId = userService.currentUserId;
                          if (userId == null) {
                            print('❌ No user ID found');
                            return;
                          }
                          
                          print('🔍 Getting salon for user: $userId');
                          final salon = await salonService.getSalonByOwnerId(userId);
                          if (salon == null) {
                            print('❌ No salon found for user');
                            return;
                          }
                          
                          print('✅ Salon found: ${salon.id}');
                          print('📞 Opening chat with customer: ${widget.booking.customerId}');
                          
                          // Get customer profile image
                          String? customerImageUrl;
                          try {
                            final customerProfile = await userService.getUserProfile(widget.booking.customerId);
                            customerImageUrl = customerProfile?.profileImageUrl;
                            print('👤 Customer image: ${customerImageUrl ?? "no image"}');
                          } catch (e) {
                            print('⚠️ Could not fetch customer image: $e');
                          }
                          
                          // Create or get conversation
                          final chatService = ChatService();
                          final conversation = await chatService.createOrGetConversation(
                            customerId: widget.booking.customerId,
                            salonId: salon.id,
                          );
                          
                          if (conversation != null) {
                            print('✅ Conversation ready: ${conversation.id}');
                            
                            // Navigate to owner chat screen
                            navigator.push(
                              MaterialPageRoute(
                                builder: (context) => OwnerChatScreen(
                                  customerId: widget.booking.customerId,
                                  customerName: widget.booking.customerName ?? 'Customer',
                                  customerImageUrl: customerImageUrl,
                                  salonId: salon.id,
                                ),
                              ),
                            );
                          } else {
                            print('❌ Failed to create conversation');
                            scaffoldMessenger.showSnackBar(
                              const SnackBar(
                                content: Text('Failed to create conversation'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        } catch (e) {
                          print('❌ Error opening chat: $e');
                          scaffoldMessenger.showSnackBar(
                            SnackBar(
                              content: Text('Error: ${e.toString()}'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.chat_outlined, size: 18),
                      label: const Text('Chat'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE57373),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: child,
    );
  }

  Widget _buildCardTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value, {Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildServiceTile(BookingServiceModel service) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.content_cut_outlined,
              size: 18,
              color: Color(0xFFE57373),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.serviceName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (service.quantity > 1)
                  Text(
                    'Qty: ${service.quantity}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ),
          Text(
            'Rs ${service.price * service.quantity}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE57373),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingRow(String label, int amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[700],
          ),
        ),
        Text(
          'Rs $amount',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Divider(height: 1, color: Colors.grey.shade200),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.schedule_outlined;
      case 'confirmed':
        return Icons.check_circle_outline;
      case 'in_progress':
        return Icons.autorenew_outlined;
      case 'completed':
        return Icons.done_all_outlined;
      case 'cancelled':
        return Icons.cancel_outlined;
      default:
        return Icons.info_outline;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'in_progress':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    return status[0].toUpperCase() + status.substring(1).replaceAll('_', ' ');
  }

  String _getPaymentMethodText(String? method) {
    if (method == null) return 'Not specified';
    return method[0].toUpperCase() + method.substring(1);
  }

  String _getPaymentStatusText(String status) {
    return status[0].toUpperCase() + status.substring(1);
  }

  Color _getPaymentStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'refunded':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _formatTime(String time) {
    try {
      final parts = time.split(':');
      final hour = int.parse(parts[0]);
      final minute = parts[1];
      final period = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      return '$displayHour:$minute $period';
    } catch (e) {
      return time;
    }
  }
}
