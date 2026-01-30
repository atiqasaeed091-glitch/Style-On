
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myapp/checkout_screen/widgets/date_selector.dart';
import 'package:myapp/checkout_screen/widgets/time_selector.dart';
import 'package:myapp/checkout_screen/widgets/checkout_button.dart';
import 'package:myapp/services/salon/salon_service.dart';

class CheckoutScreen extends StatefulWidget {
  final String salonId;
  
  const CheckoutScreen({super.key, required this.salonId});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedServiceType = 'In Saloon';
  String _selectedDate = '';
  String _selectedTime = '';
  bool _offersHomeService = false;
  bool _isLoadingSalonInfo = true;
  final SalonService _salonService = SalonService();

  @override
  void initState() {
    super.initState();
    _loadSalonInfo();
  }

  Future<void> _loadSalonInfo() async {
    try {
      final salon = await _salonService.getSalonById(widget.salonId);
      if (salon != null) {
        setState(() {
          _offersHomeService = salon.offersHomeService;
          _isLoadingSalonInfo = false;
        });
        print('🏠 Salon offers home service: $_offersHomeService');
      } else {
        setState(() {
          _offersHomeService = false;
          _isLoadingSalonInfo = false;
        });
      }
    } catch (e) {
      print('❌ Error loading salon info: $e');
      setState(() {
        _offersHomeService = false;
        _isLoadingSalonInfo = false;
      });
    }
  }

  Widget _buildHeader() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        Column(
          children: [
            Text(
              'Select Date & Time',
              style: GoogleFonts.lexend(textStyle: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  )),
            ),
            const SizedBox(height: 5),
            Text(
              'for your appointment',
              style: GoogleFonts.lexend(textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.black54,
                  )),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                _buildHeader(),
                const SizedBox(height: 30),
                
                DateSelector(
                  salonId: widget.salonId,
                  onDateSelected: (date) {
                    setState(() => _selectedDate = date);
                  },
                ),
                const SizedBox(height: 30),
                Text(
                  'Available Time Slots',
                  style: GoogleFonts.lexend(textStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87
                  )),
                ),
                const SizedBox(height: 20),
                TimeSelector(
                  salonId: widget.salonId,
                  selectedDate: _selectedDate,
                  onTimeSelected: (time) {
                    setState(() => _selectedTime = time);
                  },
                ),
                const SizedBox(height: 30),
                
                // Service Type Selection
                Text(
                  'Service Type',
                  style: GoogleFonts.lexend(textStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87
                  )),
                ),
                const SizedBox(height: 15),
                _isLoadingSalonInfo
                    ? const SizedBox(
                        height: 60,
                        child: Center(child: CircularProgressIndicator(color: Color(0xFFC92C6D))),
                      )
                    : _offersHomeService
                    ? Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedServiceType = 'In Home'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _selectedServiceType == 'In Home' ? const Color(0xFFC92C6D) : Colors.grey[300]!,
                                    width: 1.5,
                                  ),
                                ),
                                child: Center(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Radio<String>(
                                        value: 'In Home',
                                        groupValue: _selectedServiceType,
                                        onChanged: (value) => setState(() => _selectedServiceType = value!),
                                        activeColor: const Color(0xFFC92C6D),
                                      ),
                                      Text(
                                        'In Home',
                                        style: GoogleFonts.lexend(
                                          textStyle: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: _selectedServiceType == 'In Home' ? const Color(0xFFC92C6D) : Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedServiceType = 'In Saloon'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _selectedServiceType == 'In Saloon' ? const Color(0xFFC92C6D) : Colors.grey[300]!,
                                    width: 1.5,
                                  ),
                                ),
                                child: Center(
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Radio<String>(
                                        value: 'In Saloon',
                                        groupValue: _selectedServiceType,
                                        onChanged: (value) => setState(() => _selectedServiceType = value!),
                                        activeColor: const Color(0xFFC92C6D),
                                      ),
                                      Text(
                                        'In Saloon',
                                        style: GoogleFonts.lexend(
                                          textStyle: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: _selectedServiceType == 'In Saloon' ? const Color(0xFFC92C6D) : Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : GestureDetector(
                        onTap: () => setState(() => _selectedServiceType = 'In Saloon'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFFC92C6D),
                              width: 1.5,
                            ),
                          ),
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Radio<String>(
                                  value: 'In Saloon',
                                  groupValue: _selectedServiceType,
                                  onChanged: (value) => setState(() => _selectedServiceType = value!),
                                  activeColor: const Color(0xFFC92C6D),
                                ),
                                Text(
                                  'In Saloon',
                                  style: GoogleFonts.lexend(
                                    textStyle: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFC92C6D),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: CheckoutButton(
        salonId: widget.salonId,
        selectedDate: _selectedDate,
        selectedTime: _selectedTime,
        serviceType: _selectedServiceType,
      ),
    );
  }
}
