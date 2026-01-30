# Style On - Project Diagrams

## 1. Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    USERS ||--o{ SALONS : "owns"
    USERS ||--o{ BOOKINGS : "creates as customer"
    USERS ||--o{ BOOKINGS : "receives as salon owner"
    USERS ||--o{ CONVERSATIONS : "participates"
    USERS ||--o{ MESSAGES : "sends"
    USERS ||--o{ REVIEWS : "writes"
    
    SALONS ||--o{ SERVICES : "offers"
    SALONS ||--o{ SERVICE_PACKAGES : "offers"
    SALONS ||--o{ SALON_WORKING_HOURS : "has"
    SALONS ||--o{ BOOKINGS : "receives"
    SALONS ||--o{ CONVERSATIONS : "participates"
    SALONS ||--o{ REVIEWS : "receives"
    
    BOOKINGS ||--o{ BOOKING_SERVICES : "contains"
    BOOKINGS ||--o| REVIEWS : "can have"
    
    SERVICES ||--o{ BOOKING_SERVICES : "included in"
    SERVICES ||--o{ PACKAGE_SERVICES : "part of"
    
    SERVICE_PACKAGES ||--o{ PACKAGE_SERVICES : "contains"
    
    CONVERSATIONS ||--o{ MESSAGES : "contains"
    
    USERS {
        uuid id PK
        text name
        text email UK
        text phone_number
        text profile_image_url
        text user_role
        boolean is_salon_owner
        text fcm_token
        timestamp created_at
        timestamp updated_at
    }
    
    SALONS {
        uuid id PK
        uuid owner_id FK,UK
        text name
        text description
        text salon_image_url
        text address
        numeric latitude
        numeric longitude
        text phone_number
        numeric average_rating
        integer total_reviews
        boolean is_active
        boolean is_verified
        boolean offers_home_service
        integer home_service_radius_km
        text tagline
        timestamp created_at
        timestamp updated_at
    }
    
    SERVICES {
        uuid id PK
        uuid salon_id FK
        text name
        integer price
        integer duration_minutes
        boolean is_available
        text image_url
        timestamp created_at
        timestamp updated_at
    }
    
    SERVICE_PACKAGES {
        uuid id PK
        uuid salon_id FK
        text name
        text description
        integer price
        integer discount_percentage
        boolean is_available
        integer duration_minutes
        text image_url
        timestamp created_at
        timestamp updated_at
    }
    
    PACKAGE_SERVICES {
        uuid package_id PK,FK
        uuid service_id PK,FK
    }
    
    SALON_WORKING_HOURS {
        uuid id PK
        uuid salon_id FK
        integer day_of_week
        boolean is_open
        time opening_time
        time closing_time
        timestamp created_at
    }
    
    BOOKINGS {
        uuid id PK
        uuid customer_id FK
        uuid salon_id FK
        date booking_date
        time booking_time
        text service_type
        text customer_address
        numeric customer_latitude
        numeric customer_longitude
        numeric distance_km
        integer subtotal
        integer tax_percentage
        integer tax_amount
        integer total_amount
        text payment_method
        text payment_status
        text status
        text cancellation_reason
        uuid cancelled_by FK
        timestamp created_at
        timestamp updated_at
        timestamp completed_at
        timestamp cancelled_at
    }
    
    BOOKING_SERVICES {
        uuid id PK
        uuid booking_id FK
        uuid service_id FK
        text service_name
        integer price
        integer quantity
        timestamp created_at
    }
    
    CONVERSATIONS {
        uuid id PK
        uuid customer_id FK
        uuid salon_id FK
        text last_message
        timestamp last_message_at
        timestamp created_at
        timestamp updated_at
    }
    
    MESSAGES {
        uuid id PK
        uuid conversation_id FK
        uuid sender_id FK
        text message_text
        boolean is_read
        timestamp created_at
    }
    
    REVIEWS {
        uuid id PK
        uuid salon_id FK
        uuid customer_id FK
        uuid booking_id FK,UK
        integer rating
        text comment
        text reply
        timestamp reply_at
        timestamp created_at
        timestamp updated_at
    }
```

---

## 2. Class Diagram

```mermaid
classDiagram
    %% Models
    class UserModel {
        +String id
        +String name
        +String email
        +String? phoneNumber
        +String? profileImageUrl
        +String userRole
        +bool isSalonOwner
        +DateTime createdAt
        +DateTime updatedAt
        +String? fcmToken
        +fromJson(Map) UserModel
        +toJson() Map
    }
    
    class SalonModel {
        +String id
        +String ownerId
        +String name
        +String? description
        +String? salonImageUrl
        +String address
        +double? latitude
        +double? longitude
        +String? phoneNumber
        +double averageRating
        +int totalReviews
        +bool isActive
        +bool isVerified
        +bool offersHomeService
        +int homeServiceRadiusKm
        +String? tagline
        +DateTime createdAt
        +DateTime updatedAt
        +fromJson(Map) SalonModel
        +toJson() Map
    }
    
    class BookingModel {
        +String id
        +String customerId
        +String salonId
        +DateTime bookingDate
        +String bookingTime
        +String serviceType
        +String? customerAddress
        +double? customerLatitude
        +double? customerLongitude
        +double? distanceKm
        +int subtotal
        +int taxPercentage
        +int taxAmount
        +int totalAmount
        +String paymentMethod
        +String paymentStatus
        +String status
        +String? cancellationReason
        +String? cancelledBy
        +DateTime createdAt
        +DateTime updatedAt
        +DateTime? completedAt
        +DateTime? cancelledAt
        +List~ServiceModel~ services
        +String? salonName
        +String? customerName
        +fromJson(Map) BookingModel
        +toJson() Map
    }
    
    class ServiceModel {
        +String id
        +String salonId
        +String name
        +int price
        +int durationMinutes
        +bool isAvailable
        +String? imageUrl
        +DateTime createdAt
        +DateTime updatedAt
        +fromJson(Map) ServiceModel
        +toJson() Map
    }
    
    class ChatConversation {
        +String id
        +String customerId
        +String salonId
        +String? lastMessage
        +DateTime? lastMessageAt
        +DateTime createdAt
        +DateTime updatedAt
        +int unreadCount
        +fromJson(Map) ChatConversation
        +toJson() Map
    }
    
    class ChatMessage {
        +String id
        +String conversationId
        +String senderId
        +String messageText
        +bool isRead
        +DateTime createdAt
        +fromJson(Map) ChatMessage
        +toJson() Map
    }
    
    class ReviewModel {
        +String id
        +String salonId
        +String customerId
        +String? bookingId
        +int rating
        +String? comment
        +String? reply
        +DateTime? replyAt
        +DateTime createdAt
        +DateTime updatedAt
        +String? customerName
        +String? customerImageUrl
        +fromJson(Map) ReviewModel
        +toJson() Map
    }
    
    class AppNotification {
        +String id
        +String title
        +String body
        +String type
        +DateTime timestamp
        +bool isRead
        +String? relatedId
        +fromJson(Map) AppNotification
        +toJson() Map
        +copyWith() AppNotification
    }
    
    %% Services
    class AuthService {
        -SupabaseClient _supabase
        +signUp(email, password) Future~AuthResponse~
        +signIn(email, password) Future~AuthResponse~
        +signOut() Future~void~
        +getCurrentUser() User?
        +resetPassword(email) Future~void~
    }
    
    class UserService {
        -SupabaseClient _supabase
        +getCurrentUserId() Future~String?~
        +getUserProfile(userId) Future~UserModel?~
        +updateUserProfile(userId, data) Future~bool~
        +updateProfileImage(userId, imagePath) Future~String?~
        +updateFCMToken(userId, token) Future~void~
    }
    
    class SalonService {
        -SupabaseClient _supabase
        +createSalon(data) Future~String?~
        +getSalonById(salonId) Future~SalonModel?~
        +getSalonByOwnerId(ownerId) Future~SalonModel?~
        +updateSalon(salonId, data) Future~bool~
        +getNearbySalons(lat, lng, radius) Future~List~
        +uploadSalonImage(salonId, imagePath) Future~String?~
    }
    
    class BookingService {
        -SupabaseClient _supabase
        +createBooking(data) Future~String?~
        +getCustomerBookings(customerId) Future~List~BookingModel~~
        +getSalonBookings(salonId) Future~List~BookingModel~~
        +getBookingDetails(bookingId) Future~Map?~
        +updateBookingStatus(bookingId, status) Future~bool~
        +completeBooking(bookingId) Future~bool~
        +cancelBooking(bookingId, reason, userId) Future~bool~
        +getBookedTimeSlots(salonId, date) Future~List~String~~
    }
    
    class ChatService {
        -SupabaseClient _supabase
        +createOrGetConversation(customerId, salonId) Future~String?~
        +getConversations(userId, isSalonOwner) Future~List~ChatConversation~~
        +sendMessage(conversationId, senderId, message) Future~bool~
        +getMessages(conversationId) Future~List~ChatMessage~~
        +markMessagesAsRead(conversationId, userId) Future~void~
        +subscribeToMessages(conversationId, callback) RealtimeChannel
        +getUnreadCount(conversationId, userId) Future~int~
    }
    
    class FCMService {
        -FirebaseMessaging _messaging
        -FlutterLocalNotificationsPlugin _notifications
        +initialize() Future~void~
        +requestPermission() Future~bool~
        +getToken() Future~String?~
        +saveTokenToDatabase(userId, token) Future~void~
        +setActiveConversation(conversationId) void
        +clearActiveConversation() void
        -_handleForegroundMessage(message) void
        -_handleBackgroundMessage(message) Future~void~
        -_showLocalNotification(title, body, payload) Future~void~
    }
    
    class AppNotificationService {
        -SharedPreferences _prefs
        -List~Function~ _listeners
        +addNotification(title, body, type, relatedId) Future~void~
        +getNotifications() Future~List~AppNotification~~
        +getUnreadCount() Future~int~
        +markAsRead(notificationId) Future~void~
        +markAllAsRead() Future~void~
        +clearAllNotifications() Future~void~
        +deleteNotification(notificationId) Future~void~
        +addListener(listener) void
        +removeListener(listener) void
    }
    
    class StorageService {
        -SupabaseClient _supabase
        +uploadImage(bucket, path, file) Future~String?~
        +deleteImage(bucket, path) Future~bool~
        +getPublicUrl(bucket, path) String
    }
    
    %% Controllers
    class HomeController {
        -SalonService _salonService
        +userLocation RxString
        +nearbySalons RxList
        +isLoading RxBool
        +loadNearbySalons() Future~void~
        +updateLocation(location) void
    }
    
    class CartProvider {
        -List~CartItem~ _items
        +items List~CartItem~
        +totalPrice double
        +addItem(item) void
        +removeItem(itemId) void
        +clearCart() void
        +calculateTotal() double
    }
    
    class SaloonSetupController {
        +currentStep RxInt
        +salonData RxMap
        +saveLocation(data) Future~bool~
        +saveServices(services) Future~bool~
        +saveAvailability(hours) Future~bool~
        +saveProfileImage(imagePath) Future~bool~
        +completeSalonSetup() Future~bool~
    }
    
    %% Relationships
    UserModel "1" --> "0..*" SalonModel : owns
    UserModel "1" --> "0..*" BookingModel : creates
    UserModel "1" --> "0..*" ChatMessage : sends
    UserModel "1" --> "0..*" ReviewModel : writes
    
    SalonModel "1" --> "0..*" ServiceModel : offers
    SalonModel "1" --> "0..*" BookingModel : receives
    SalonModel "1" --> "0..*" ChatConversation : participates
    SalonModel "1" --> "0..*" ReviewModel : receives
    
    BookingModel "1" --> "0..*" ServiceModel : includes
    BookingModel "1" --> "0..1" ReviewModel : has
    
    ChatConversation "1" --> "0..*" ChatMessage : contains
    
    AuthService ..> UserModel : uses
    UserService ..> UserModel : manages
    SalonService ..> SalonModel : manages
    BookingService ..> BookingModel : manages
    ChatService ..> ChatConversation : manages
    ChatService ..> ChatMessage : manages
    
    HomeController ..> SalonService : uses
    CartProvider ..> ServiceModel : uses
    SaloonSetupController ..> SalonService : uses
    
    FCMService ..> AppNotificationService : triggers
```

---

## 3. Sequence Diagrams

### 3.1 Customer Booking Flow

```mermaid
sequenceDiagram
    actor Customer
    participant UI as Booking Screen
    participant Controller as Booking Controller
    participant Service as Booking Service
    participant DB as Supabase DB
    participant FCM as FCM Service
    participant Owner as Salon Owner
    
    Customer->>UI: Select salon & services
    UI->>UI: Add to cart
    Customer->>UI: Proceed to checkout
    UI->>UI: Select date & time
    UI->>Controller: Check available slots
    Controller->>Service: getBookedTimeSlots(salonId, date)
    Service->>DB: Query bookings table
    DB-->>Service: Return booked slots
    Service-->>Controller: Available slots
    Controller-->>UI: Display available times
    
    Customer->>UI: Select time & service type
    Customer->>UI: Confirm booking
    UI->>Controller: Create booking
    Controller->>Service: createBooking(bookingData)
    Service->>DB: INSERT into bookings
    Service->>DB: INSERT into booking_services
    DB-->>Service: Booking created
    
    Note over DB,FCM: Supabase Webhook Triggered
    DB->>FCM: Trigger Edge Function
    FCM->>FCM: Format notification
    FCM->>Owner: Send push notification
    
    Service-->>Controller: Booking ID
    Controller-->>UI: Success
    UI->>Customer: Show success screen
```

### 3.2 Real-time Chat Flow

```mermaid
sequenceDiagram
    actor User1 as Customer
    actor User2 as Salon Owner
    participant UI1 as Customer Chat UI
    participant UI2 as Owner Chat UI
    participant Service as Chat Service
    participant DB as Supabase DB
    participant RT as Realtime Channel
    participant FCM as FCM Service
    
    User1->>UI1: Open chat with salon
    UI1->>Service: createOrGetConversation(customerId, salonId)
    Service->>DB: Query/Create conversation
    DB-->>Service: Conversation ID
    Service-->>UI1: Conversation details
    
    UI1->>Service: subscribeToMessages(conversationId)
    Service->>RT: Subscribe to channel
    RT-->>UI1: Connected
    
    UI1->>Service: getMessages(conversationId)
    Service->>DB: Query messages
    DB-->>Service: Message history
    Service-->>UI1: Display messages
    
    User1->>UI1: Type & send message
    UI1->>Service: sendMessage(conversationId, senderId, text)
    Service->>DB: INSERT into messages
    Service->>DB: UPDATE conversation.last_message
    DB-->>Service: Message created
    
    Note over DB,RT: Realtime Broadcast
    DB->>RT: Broadcast new message
    RT->>UI1: Message received (own)
    RT->>UI2: Message received (if online)
    
    alt Owner is offline
        DB->>FCM: Trigger notification
        FCM->>User2: Push notification
    end
    
    UI2->>UI2: Display new message
    User2->>UI2: View message
    UI2->>Service: markMessagesAsRead(conversationId, userId)
    Service->>DB: UPDATE messages SET is_read=true
    DB-->>Service: Updated
    Service->>RT: Broadcast read status
    RT->>UI1: Update message status (double tick)
```

### 3.3 Salon Owner Dashboard Load

```mermaid
sequenceDiagram
    actor Owner as Salon Owner
    participant UI as Dashboard UI
    participant Controller as Dashboard Controller
    participant BookingService as Booking Service
    participant SalonService as Salon Service
    participant NotifService as Notification Service
    participant DB as Supabase DB
    participant GPS as Location Service
    
    Owner->>UI: Open dashboard
    
    par Load Location
        UI->>GPS: Request current location
        GPS-->>UI: Coordinates
        UI->>GPS: Reverse geocode
        GPS-->>UI: City name
        UI->>UI: Display location
    and Load Salon Info
        UI->>Controller: Load salon data
        Controller->>SalonService: getSalonByOwnerId(ownerId)
        SalonService->>DB: Query salons table
        DB-->>SalonService: Salon details
        SalonService-->>Controller: Salon data
        Controller-->>UI: Display salon name
    and Load Bookings
        UI->>Controller: Load today's bookings
        Controller->>BookingService: getSalonBookings(salonId)
        BookingService->>DB: Query bookings with filters
        DB-->>BookingService: Booking list
        BookingService-->>Controller: Bookings data
        Controller->>Controller: Calculate stats
        Controller-->>UI: Display stats & appointments
    and Load Notifications
        UI->>NotifService: getUnreadCount()
        NotifService->>NotifService: Read from cache
        NotifService-->>UI: Unread count
        UI->>UI: Display badge
    end
    
    UI->>Owner: Dashboard ready
```

### 3.4 Notification Flow

```mermaid
sequenceDiagram
    participant Event as Trigger Event
    participant DB as Supabase DB
    participant Webhook as Webhook/Trigger
    participant EdgeFunc as Edge Function
    participant FCM as Firebase FCM
    participant Device as User Device
    participant App as Flutter App
    participant NotifService as App Notification Service
    participant UI as UI
    
    Event->>DB: New booking/message created
    DB->>Webhook: Trigger webhook/function
    Webhook->>EdgeFunc: Call send-fcm-notification
    
    EdgeFunc->>EdgeFunc: Format notification data
    EdgeFunc->>DB: Get user's FCM token
    DB-->>EdgeFunc: FCM token
    
    EdgeFunc->>FCM: Send notification request
    FCM-->>EdgeFunc: Notification sent
    EdgeFunc-->>Webhook: Success
    
    FCM->>Device: Push notification
    
    alt App in Foreground
        Device->>App: Notification received
        App->>NotifService: addNotification(title, body, type)
        NotifService->>NotifService: Save to cache
        NotifService->>UI: Notify listeners
        UI->>UI: Update badge count
        App->>App: Show local notification
    else App in Background
        Device->>Device: Show system notification
        Device->>App: User taps notification
        App->>App: Navigate to relevant screen
    end
```

### 3.5 Authentication Flow

```mermaid
sequenceDiagram
    actor User
    participant UI as Login Screen
    participant AuthService as Auth Service
    participant Supabase as Supabase Auth
    participant UserService as User Service
    participant DB as Database
    participant FCM as FCM Service
    participant Nav as Navigator
    
    User->>UI: Enter email & password
    User->>UI: Tap login
    UI->>AuthService: signIn(email, password)
    AuthService->>Supabase: Sign in request
    
    alt Valid Credentials
        Supabase-->>AuthService: Auth token & user
        AuthService-->>UI: Success
        
        UI->>UserService: getUserProfile(userId)
        UserService->>DB: Query user_profiles
        DB-->>UserService: User data
        UserService-->>UI: User profile
        
        UI->>FCM: getToken()
        FCM-->>UI: FCM token
        UI->>UserService: updateFCMToken(userId, token)
        UserService->>DB: UPDATE users SET fcm_token
        
        UI->>UI: Check user role
        
        alt Customer
            UI->>Nav: Navigate to BottomNavBar
        else Salon Owner
            UI->>Nav: Navigate to SalonOwnerDashboard
        end
        
    else Invalid Credentials
        Supabase-->>AuthService: Error
        AuthService-->>UI: Login failed
        UI->>User: Show error message
    end
```

---

## 4. Component Architecture Diagram

```mermaid
graph TB
    subgraph "Presentation Layer"
        UI[UI Screens]
        Widgets[Reusable Widgets]
    end
    
    subgraph "Business Logic Layer"
        Controllers[GetX Controllers]
        Providers[State Providers]
        ViewModels[View Models]
    end
    
    subgraph "Data Layer"
        Models[Data Models]
        Services[Services]
    end
    
    subgraph "External Services"
        Supabase[Supabase Backend]
        Firebase[Firebase FCM]
        Maps[Location Services]
    end
    
    UI --> Controllers
    UI --> Providers
    UI --> ViewModels
    UI --> Widgets
    
    Controllers --> Services
    Providers --> Services
    ViewModels --> Services
    
    Services --> Models
    Services --> Supabase
    Services --> Firebase
    Services --> Maps
    
    Supabase --> DB[(PostgreSQL)]
    Supabase --> Storage[(Storage)]
    Supabase --> Realtime[Realtime]
    Supabase --> EdgeFunc[Edge Functions]
```

---

## 5. Deployment Architecture

```mermaid
graph LR
    subgraph "Client Apps"
        Android[Android App]
        iOS[iOS App]
    end
    
    subgraph "Supabase Cloud"
        Auth[Supabase Auth]
        DB[(PostgreSQL)]
        Storage[Storage Bucket]
        Realtime[Realtime Server]
        EdgeFunc[Edge Functions]
    end
    
    subgraph "Firebase"
        FCM[Cloud Messaging]
    end
    
    subgraph "External APIs"
        Maps[OpenStreetMap]
        Geocoding[Geocoding API]
    end
    
    Android --> Auth
    iOS --> Auth
    
    Android --> DB
    iOS --> DB
    
    Android --> Storage
    iOS --> Storage
    
    Android --> Realtime
    iOS --> Realtime
    
    DB --> EdgeFunc
    EdgeFunc --> FCM
    
    FCM --> Android
    FCM --> iOS
    
    Android --> Maps
    iOS --> Maps
    
    Android --> Geocoding
    iOS --> Geocoding
```

---

## Diagram Usage Guide

### **ERD (Entity Relationship Diagram)**
- Shows complete database structure
- All tables, columns, and relationships
- Primary keys (PK), Foreign keys (FK), Unique keys (UK)
- Cardinality relationships (one-to-many, many-to-many)

### **Class Diagram**
- Shows all major classes in the application
- Models, Services, Controllers
- Properties and methods
- Relationships and dependencies

### **Sequence Diagrams**
- **Booking Flow:** Complete customer booking process
- **Chat Flow:** Real-time messaging with notifications
- **Dashboard Load:** Salon owner dashboard initialization
- **Notification Flow:** Push notification delivery
- **Authentication Flow:** User login process

### **Architecture Diagrams**
- **Component Architecture:** Layer separation
- **Deployment Architecture:** System infrastructure

---

**Generated:** November 27, 2024  
**Project:** Style On - Salon Booking Application
