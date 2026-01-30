# Style On - Salon Booking Application Blueprint

## 📱 Application Overview

**Style On** is a comprehensive dual-role Flutter salon booking application that connects customers with salons for beauty services. The app supports both customer and salon owner experiences with real-time chat, booking management, notifications, and location-based services.

### **App Name:** Style On
### **Primary Color:** #6D214F (Deep Purple)
### **Secondary Color:** #8B3A62 (Light Purple)
### **Accent Color:** #E57373 (Coral Red)

---

## 🎯 Core Features

### **Dual Role System**
- **Customer Role:** Browse salons, book services, chat with salons, manage bookings
- **Salon Owner Role:** Manage salon profile, receive bookings, chat with customers, track business

### **Authentication & Onboarding**
- ✅ Splash screen with animated logo
- ✅ Phone number authentication
- ✅ Google Sign-In integration
- ✅ OTP verification
- ✅ Username setup
- ✅ Role selection (Customer/Salon Owner)
- ✅ Forgot password functionality

---

## 👥 Customer Features

### **Home Screen**
- ✅ GPS-based location detection with city display
- ✅ Search functionality for salons and services
- ✅ **"Try Hair Style" feature** - Virtual hair try-on with image upload
- ✅ Nearest salons list with distance calculation
- ✅ Most recommended salons section
- ✅ Real-time notification badge

### **Salon Discovery**
- ✅ Location-based salon search (30km radius)
- ✅ Salon details with tabbed navigation (About, Services, Packages, Reviews)
- ✅ Service selection with shopping cart
- ✅ Real-time price calculation
- ✅ Dynamic service and package display from database
- ✅ Review and rating system

### **Booking Flow**
- ✅ Date selection with calendar
- ✅ Time slot selection (booked slots disabled)
- ✅ Service type selection (In Salon / At Home)
- ✅ Location picker for home services (OpenStreetMap integration)
- ✅ Payment method selection (Cash/Card with dynamic tax)
- ✅ Order summary and confirmation
- ✅ Booking success screen

### **Bookings Management**
- ✅ View all bookings (Past, Upcoming, Completed, Cancelled)
- ✅ Booking details dialog with full information
- ✅ Cancel bookings with reason
- ✅ Track booking status
- ✅ View service location on map

### **Messaging**
- ✅ WhatsApp-style chat interface
- ✅ Real-time messaging with Supabase
- ✅ Unread message badges
- ✅ Message read receipts (double tick system)
- ✅ Auto-mark messages as read when viewing
- ✅ Chat with salons

### **Profile Management**
- ✅ View and edit profile
- ✅ Update profile picture
- ✅ Change password with validation
- ✅ Update phone number
- ✅ Logout functionality

### **Notifications**
- ✅ In-app notification center
- ✅ Push notifications via FCM
- ✅ Notification badges with unread count
- ✅ Booking and message notifications
- ✅ Cached notifications with SharedPreferences
- ✅ Swipe to delete notifications
- ✅ Clear all notifications

---

## 🏪 Salon Owner Features

### **Dashboard**
- ✅ GPS-based current location display
- ✅ Today's booking summary (Pending, Completed, Cancelled)
- ✅ Upcoming appointments list
- ✅ Quick stats cards
- ✅ Real-time notification badge

### **Salon Setup**
- ✅ Multi-step salon registration
- ✅ Add salon location with map
- ✅ Add services with images and pricing
- ✅ Set availability schedule
- ✅ Upload salon profile and cover images
- ✅ Configure home service availability

### **Booking Management**
- ✅ View all bookings in tabs (Past, Upcoming, Completed, Cancelled)
- ✅ Booking details dialog with customer info
- ✅ Mark bookings as completed
- ✅ Cancel bookings with reason
- ✅ View customer location for home services
- ✅ Chat with customers directly from booking details

### **Customer Communication**
- ✅ Dedicated owner chat screen
- ✅ Real-time messaging with customers
- ✅ Unread message count
- ✅ Message read receipts
- ✅ Customer profile images in chat

### **Profile & Settings**
- ✅ View and edit salon owner profile
- ✅ Update profile picture
- ✅ Change password
- ✅ Update phone number
- ✅ View reviews and ratings
- ✅ Logout with confirmation

### **Notifications**
- ✅ Receive booking notifications
- ✅ Receive message notifications
- ✅ In-app notification center
- ✅ Push notifications via FCM
- ✅ Notification management

---

## 🛠️ Technical Architecture

### **State Management**
- **GetX** for reactive state management
- **Controllers:**
  - `HomeController` - Home screen state
  - `SaloonSetupController` - Salon setup flow
  - `CartProvider` - Shopping cart management

### **Backend Services**

#### **Supabase Integration**
- **Authentication:** User auth with email/password and Google Sign-In
- **Database:** PostgreSQL for all data storage
- **Storage:** Image uploads (profile, salon, service images)
- **Real-time:** Live chat messaging
- **Edge Functions:** FCM notification sending

#### **Firebase Services**
- **Firebase Cloud Messaging (FCM):** Push notifications
- **Firebase Core:** App initialization

#### **Service Layer**
```
services/
├── auth/
│   ├── auth_service.dart - Authentication logic
│   └── google_sign_in_service.dart - Google OAuth
├── booking/
│   └── booking_service.dart - Booking CRUD operations
├── chat/
│   └── chat_service.dart - Real-time messaging
├── notification/
│   ├── fcm_service.dart - FCM integration
│   ├── notification_service.dart - Local notifications
│   └── app_notification_service.dart - In-app notifications
├── review/
│   └── review_service.dart - Reviews and ratings
├── salon/
│   ├── salon_service.dart - Salon CRUD
│   ├── salon_service_service.dart - Service management
│   ├── salon_package_service.dart - Package management
│   └── salon_availability_service.dart - Availability
├── storage/
│   └── storage_service.dart - Image uploads
└── user/
    ├── user_service.dart - User profile management
    └── user_profile_service.dart - Profile operations
```

### **Database Schema**

#### **Core Tables**
- `users` - User accounts (customers and salon owners)
- `user_profiles` - Extended user information
- `salons` - Salon information and settings
- `salon_services` - Services offered by salons
- `salon_packages` - Service packages
- `salon_availability` - Salon working hours
- `bookings` - Booking records
- `booking_services` - Services in each booking
- `conversations` - Chat conversations
- `messages` - Chat messages
- `reviews` - Salon reviews and ratings
- `fcm_tokens` - Device tokens for push notifications

#### **Key Features**
- Row Level Security (RLS) policies
- Database triggers for notifications
- Supabase webhooks for booking notifications
- Real-time subscriptions for chat

### **Notification System**

#### **Push Notifications (FCM)**
- Background message handling
- Foreground message handling
- Notification tap navigation
- Token management and sync

#### **In-App Notifications**
- Cached with SharedPreferences
- Real-time badge updates
- Notification types: booking, message, general
- Swipe to delete
- Mark as read functionality

### **Location Services**
- **Geolocator** - GPS location detection
- **Geocoding** - Address to coordinates conversion
- **Flutter Map** - OpenStreetMap integration
- **Polyline Points** - Route drawing
- Distance calculation for nearby salons

---

## 📁 Project Structure

```
lib/
├── main.dart - App entry point
├── bottom_nav_bar.dart - Customer navigation
│
├── models/ - Data models
│   ├── app_notification.dart
│   ├── booking_model.dart
│   ├── cart_item.dart
│   ├── chat_conversation.dart
│   ├── chat_message.dart
│   ├── review_model.dart
│   ├── salon_availability_model.dart
│   ├── salon_model.dart
│   ├── salon_package_model.dart
│   ├── salon_service_model.dart
│   ├── service_model.dart
│   ├── user_model.dart
│   └── user_profile_model.dart
│
├── services/ - Backend services (see above)
│
├── controllers/ - GetX controllers
│   ├── home_controller.dart
│   └── saloon_setup_controller.dart
│
├── providers/
│   └── cart_provider.dart
│
├── viewmodels/
│   ├── booking_viewmodel.dart
│   ├── chat_viewmodel.dart
│   ├── home_viewmodel.dart
│   ├── profile_viewmodel.dart
│   └── saloon_details_viewmodel.dart
│
├── splash_screen/
│   ├── splashscreen.dart
│   └── splash_goodies.dart
│
├── login_screen/
│   ├── login_screen.dart
│   └── widgets/
│
├── signup_screen/
│   ├── signup_screen.dart
│   └── widgets/
│
├── otp_screen/
│   ├── otp_screen.dart
│   └── widgets/
│
├── username_screen/
│   ├── username_screen.dart
│   └── widgets/
│
├── home_screen/
│   ├── home_screen.dart
│   ├── search_screen.dart
│   ├── try_hair_style_screen.dart - NEW: Virtual hair try-on
│   └── widgets/
│       ├── home_screen_app_bar.dart
│       ├── home_screen_body.dart
│       ├── barbershop_card.dart
│       └── most_recommended_card.dart
│
├── saloon_details_screen/
│   ├── saloon_details_screen.dart
│   └── widgets/
│       ├── about_section.dart
│       ├── services_section.dart
│       ├── packages_section.dart
│       ├── reviews_section.dart
│       └── bottom_price_bar.dart
│
├── checkout_screen/
│   ├── checkout_screen.dart
│   ├── final_checkout_screen.dart
│   └── widgets/
│
├── bookings_screen/
│   ├── bookings_screen.dart
│   └── widgets/
│
├── location_screen/
│   └── location_screen.dart - Map view for bookings
│
├── messages_screen/
│   ├── messages_screen.dart
│   └── widgets/
│
├── chat_screen/
│   ├── chat_screen.dart
│   └── widgets/
│
├── profile_screen/
│   ├── profile_screen.dart
│   ├── edit_profile_screen.dart
│   └── widgets/
│
├── saloon_owner_dashboard/
│   ├── saloon_owner_dashboard_screen.dart
│   ├── saloon_owner_bookings_screen.dart
│   ├── saloon_owner_messages_screen.dart
│   ├── saloon_owner_profile_screen.dart
│   ├── notifications_screen.dart - NEW: In-app notifications
│   ├── reviews_screen.dart
│   ├── change_password_screen.dart
│   ├── update_phone_number_screen.dart
│   ├── update_profile_screen.dart
│   └── widgets/
│       ├── dashboard_header.dart - With notification badge
│       ├── booking_summary_card.dart
│       ├── status_card.dart
│       ├── appointment_card.dart
│       ├── booking_details_dialog.dart - NEW: Redesigned
│       ├── owner_booking_card.dart
│       ├── owner_chat_screen.dart
│       ├── owner_chat_tile.dart
│       └── dashboard_bottom_nav.dart
│
├── saloon_setup_screen/
│   ├── saloon_setup_screen.dart
│   ├── add_location_screen.dart
│   ├── add_services_screen.dart
│   ├── availability_screen.dart
│   ├── add_profile_image_screen.dart
│   ├── home_service_availability_screen.dart
│   └── widgets/
│
└── success_screen/
    └── success_screen.dart
```

---

## 🎨 Design System

### **Color Palette**
```dart
Primary: Color(0xFF6D214F)      // Deep Purple
Secondary: Color(0xFF8B3A62)    // Light Purple
Accent: Color(0xFFE57373)       // Coral Red
Background: Color(0xFFF5F5F5)   // Light Gray
Card: Colors.white
Border: Colors.grey.shade200
Text: Colors.black87
Subtitle: Colors.grey[600]
```

### **Typography**
- **Font Family:** System default (clean, modern)
- **Headings:** Bold, 18-22px
- **Body:** Regular, 14-16px
- **Captions:** 12-13px, gray color

### **UI Components**

#### **Cards**
- White background
- Rounded corners (12-16px)
- Subtle borders (Colors.grey.shade200)
- Minimal shadows

#### **Buttons**
- Primary: Purple gradient or solid
- Secondary: Outlined with gray border
- Destructive: Red background
- Padding: 14-16px vertical
- Border radius: 8-12px

#### **Dialogs**
- Rounded corners (16px)
- White background
- Icon at top in colored circle
- Title and message
- Action buttons at bottom

#### **Badges**
- Red circular badge for notifications
- Shows count (99+ for >99)
- Positioned top-right of icons

---

## 📦 Key Dependencies

```yaml
dependencies:
  # Core
  flutter_sdk
  
  # State Management & Navigation
  get: ^4.7.2
  page_transition: ^2.1.0
  
  # UI Components
  animated_splash_screen: ^1.3.0
  smooth_page_indicator: ^1.2.1
  google_fonts: ^6.3.2
  font_awesome_flutter: ^10.12.0
  
  # Backend
  supabase_flutter: ^2.9.1
  firebase_core: ^3.8.1
  firebase_messaging: ^15.1.5
  
  # Storage & Cache
  get_storage: ^2.1.1
  shared_preferences: (via supabase)
  
  # Location
  geolocator: ^12.0.0
  geocoding: ^4.0.0
  flutter_map: ^6.1.0
  latlong2: ^0.9.0
  flutter_polyline_points: ^2.1.0
  
  # Media
  image_picker: ^1.1.2
  url_launcher: ^6.3.2
  
  # Notifications
  flutter_local_notifications: ^17.0.0
  
  # Auth
  google_sign_in: ^6.2.1
  crypto: ^3.0.3
  
  # Utilities
  intl: ^0.20.2
  http: ^1.1.0
  permission_handler: ^11.3.1
  uuid: ^4.0.0
```

---

## 🔔 Notification Flow

### **Booking Notifications**
1. Customer creates booking → Inserted into `bookings` table
2. Supabase webhook triggers Edge Function
3. Edge Function sends FCM notification to salon owner
4. Salon owner receives push notification
5. Notification saved to in-app cache
6. Badge updates in real-time

### **Message Notifications**
1. User sends message → Inserted into `messages` table
2. Database trigger calls Edge Function
3. FCM notification sent to recipient
4. Notification saved to cache
5. Badge updates
6. Auto-suppressed if user is in active chat

---

## 🚀 Recent Major Updates

### **Notification System (NEW)**
- ✅ In-app notification center for both roles
- ✅ FCM integration with background/foreground handling
- ✅ Notification caching with SharedPreferences
- ✅ Real-time badge updates
- ✅ Swipe to delete notifications
- ✅ Clear all functionality
- ✅ Notification types: booking, message, general

### **Booking Details Dialog (REDESIGNED)**
- ✅ Clean white card design
- ✅ Sectioned information layout
- ✅ Customer details with icons
- ✅ Services list with pricing
- ✅ Payment information
- ✅ Location display for home services
- ✅ Cancellation details if applicable
- ✅ Chat button to message customer

### **Try Hair Style Feature (NEW)**
- ✅ Virtual hair try-on screen
- ✅ Upload user photo
- ✅ Upload hairstyle reference
- ✅ Modern card-based UI
- ✅ Ready for AI integration

### **UI/UX Improvements**
- ✅ Redesigned confirmation dialogs (exit app, complete booking)
- ✅ GPS location detection on dashboard
- ✅ Notification badges on all screens
- ✅ Improved booking cards
- ✅ Better spacing and typography
- ✅ Consistent theme across app

### **App Branding**
- ✅ App name changed to "Style On"
- ✅ Custom splash screen with purple theme
- ✅ Removed Flutter icon from launch

---

## 🔐 Security Features

- ✅ Row Level Security (RLS) on all tables
- ✅ Secure authentication with Supabase
- ✅ Google OAuth integration
- ✅ Password validation and encryption
- ✅ Token-based FCM authentication
- ✅ Secure image storage with Supabase Storage

---

## 📊 Database Triggers & Functions

### **Triggers**
- `on_auth_user_created` - Create user profile on signup
- `update_updated_at` - Auto-update timestamps
- Booking notification trigger (via webhook)

### **Edge Functions**
- `send-fcm-notification` - Send push notifications
  - Handles booking notifications
  - Handles message notifications
  - Formats notification data
  - Sends to FCM API

---

## 🎯 Future Enhancements

### **Planned Features**
- [ ] AI-powered hair style try-on implementation
- [ ] Payment gateway integration
- [ ] Advanced analytics for salon owners
- [ ] Loyalty program and rewards
- [ ] Multi-language support
- [ ] Dark mode theme
- [ ] Social media sharing
- [ ] Appointment reminders
- [ ] Salon staff management
- [ ] Revenue tracking and reports

---

## 📝 Development Notes

### **Code Quality**
- Clean architecture with separation of concerns
- Reusable widget components
- Consistent naming conventions
- Comprehensive error handling
- Loading states for async operations

### **Performance**
- Optimized image loading
- Efficient state management with GetX
- Cached data where appropriate
- Lazy loading for lists
- Debounced search functionality

### **Testing**
- Manual testing on Android devices
- Real-time feature testing with Supabase
- FCM notification testing
- Location services testing

---

## 🔧 Setup Instructions

### **Prerequisites**
1. Flutter SDK installed
2. Supabase project created
3. Firebase project created
4. Android/iOS development environment

### **Configuration**
1. Update `lib/main.dart` with Supabase credentials
2. Add Firebase configuration files
3. Configure Google Sign-In
4. Set up Supabase Edge Functions
5. Configure database webhooks
6. Update FCM server key in Edge Function

### **Running the App**
```bash
flutter pub get
flutter run
```

---

## 📄 License & Credits

**Project:** Style On - Salon Booking Application  
**Platform:** Flutter (Android/iOS)  
**Backend:** Supabase + Firebase  
**Architecture:** Clean Architecture with GetX  

---

**Last Updated:** November 27, 2024  
**Version:** 2.0.0  
**Status:** Active Development
