import 'dart:io';
import 'package:get/get.dart';
import 'package:myapp/models/salon_model.dart';
import 'package:myapp/models/service_model.dart';
import 'package:myapp/models/working_hours_model.dart';
import 'package:myapp/services/salon/salon_service.dart';
import 'package:myapp/services/salon/salon_services_management_service.dart';
import 'package:myapp/services/salon/working_hours_service.dart';
import 'package:myapp/services/storage/storage_service.dart';
import 'package:myapp/services/salon/location_service.dart';

class SalonSetupViewModel extends GetxController {
  final SalonService _salonService = SalonService();
  final SalonServicesManagementService _servicesManagementService = SalonServicesManagementService();
  final WorkingHoursService _workingHoursService = WorkingHoursService();
  final StorageService _storageService = StorageService();
  final LocationService _locationService = LocationService();

  // Observables
  final _isLoading = false.obs;
  final _errorMessage = ''.obs;
  final _currentStep = 0.obs;
  final _salon = Rxn<SalonModel>();

  // Setup data
  final _salonName = ''.obs;
  final _salonDescription = ''.obs;
  final _phoneNumber = ''.obs;
  final _address = ''.obs;
  final _latitude = Rxn<double>();
  final _longitude = Rxn<double>();
  final _profileImage = Rxn<File>();
  final _coverImage = Rxn<File>();
  final _selectedServices = <ServiceModel>[].obs;
  final _workingHours = <WorkingHoursModel>[].obs;

  // Getters
  bool get isLoading => _isLoading.value;
  String get errorMessage => _errorMessage.value;
  int get currentStep => _currentStep.value;
  SalonModel? get salon => _salon.value;
  String get salonName => _salonName.value;
  String get salonDescription => _salonDescription.value;
  String get phoneNumber => _phoneNumber.value;
  String get address => _address.value;
  double? get latitude => _latitude.value;
  double? get longitude => _longitude.value;
  File? get profileImage => _profileImage.value;
  File? get coverImage => _coverImage.value;
  List<ServiceModel> get selectedServices => _selectedServices;
  List<WorkingHoursModel> get workingHours => _workingHours;

  // Setters
  void setSalonName(String name) => _salonName.value = name;
  void setSalonDescription(String description) => _salonDescription.value = description;
  void setPhoneNumber(String phone) => _phoneNumber.value = phone;
  void setAddress(String addr) => _address.value = addr;
  void setLocation(double lat, double lng) {
    _latitude.value = lat;
    _longitude.value = lng;
  }
  void setProfileImage(File image) => _profileImage.value = image;
  void setCoverImage(File image) => _coverImage.value = image;
  void setCurrentStep(int step) => _currentStep.value = step;

  /// Get current location
  Future<bool> getCurrentLocation() async {
    try {
      _isLoading.value = true;
      final position = await _locationService.getCurrentLocation();
      
      if (position != null) {
        setLocation(position.latitude, position.longitude);
        _isLoading.value = false;
        return true;
      }
      
      _errorMessage.value = 'Unable to get current location';
      _isLoading.value = false;
      return false;
    } catch (e) {
      _errorMessage.value = 'Error getting location: $e';
      _isLoading.value = false;
      return false;
    }
  }

  /// Add service to selected services
  void addService(ServiceModel service) {
    _selectedServices.add(service);
  }

  /// Remove service from selected services
  void removeService(String serviceId) {
    _selectedServices.removeWhere((s) => s.id == serviceId);
  }

  /// Set working hours
  void setWorkingHours(List<WorkingHoursModel> hours) {
    _workingHours.assignAll(hours);
  }

  /// Create salon profile
  Future<bool> createSalonProfile() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      // Validate required fields
      if (_salonName.value.isEmpty || _address.value.isEmpty) {
        _errorMessage.value = 'Please fill all required fields';
        _isLoading.value = false;
        return false;
      }

      // Create salon
      final result = await _salonService.createSalon(
        name: _salonName.value,
        description: _salonDescription.value,
        phoneNumber: _phoneNumber.value,
        address: _address.value,
        latitude: _latitude.value,
        longitude: _longitude.value,
      );

      if (!result['success']) {
        _errorMessage.value = result['message'] ?? 'Failed to create salon';
        _isLoading.value = false;
        return false;
      }

      _salon.value = result['salon'] as SalonModel;

      // Upload images if provided
      if (_profileImage.value != null && _salon.value != null) {
        await _uploadProfileImage(_salon.value!.id);
      }
      if (_coverImage.value != null && _salon.value != null) {
        await _uploadCoverImage(_salon.value!.id);
      }

      // Add services
      if (_selectedServices.isNotEmpty && _salon.value != null) {
        await _addSalonServices(_salon.value!.id);
      }

      // Set working hours
      if (_workingHours.isNotEmpty && _salon.value != null) {
        await _setWorkingHours(_salon.value!.id);
      }

      _isLoading.value = false;
      return true;
    } catch (e) {
      _errorMessage.value = 'An error occurred: $e';
      _isLoading.value = false;
      return false;
    }
  }

  /// Upload profile image
  Future<void> _uploadProfileImage(String salonId) async {
    if (_profileImage.value == null) return;

    final url = await _storageService.uploadSalonProfileImage(
      salonId: salonId,
      imageFile: _profileImage.value!,
    );

    if (url != null) {
      await _salonService.updateSalon(salonId, {'profile_image_url': url});
    }
  }

  /// Upload cover image
  Future<void> _uploadCoverImage(String salonId) async {
    if (_coverImage.value == null) return;

    final url = await _storageService.uploadSalonCoverImage(
      salonId: salonId,
      imageFile: _coverImage.value!,
    );

    if (url != null) {
      await _salonService.updateSalon(salonId, {'cover_image_url': url});
    }
  }

  /// Add salon services
  Future<void> _addSalonServices(String salonId) async {
    for (final service in _selectedServices) {
      await _servicesManagementService.createService(
        salonId: salonId,
        name: service.name,
        price: service.price,
        durationMinutes: service.durationMinutes,
        categoryId: service.categoryId,
        description: service.description,
      );
    }
  }

  /// Set working hours
  Future<void> _setWorkingHours(String salonId) async {
    final workingHoursList = _workingHours.map((wh) {
      return {
        'day_of_week': wh.dayOfWeek,
        'is_open': wh.isOpen,
        'opening_time': wh.openingTime,
        'closing_time': wh.closingTime,
      };
    }).toList();

    await _workingHoursService.setMultipleWorkingHours(
      salonId: salonId,
      workingHoursList: workingHoursList,
    );
  }

  /// Reset setup data
  void resetSetupData() {
    _salonName.value = '';
    _salonDescription.value = '';
    _phoneNumber.value = '';
    _address.value = '';
    _latitude.value = null;
    _longitude.value = null;
    _profileImage.value = null;
    _coverImage.value = null;
    _selectedServices.clear();
    _workingHours.clear();
    _currentStep.value = 0;
    _errorMessage.value = '';
  }

  /// Clear error message
  void clearError() {
    _errorMessage.value = '';
  }
}
