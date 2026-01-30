import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:myapp/providers/cart_provider.dart';
import 'package:myapp/services/user/user_service.dart';
import 'package:myapp/services/notification/notification_service.dart';
import 'package:myapp/services/notification/fcm_service.dart';
import 'package:myapp/services/chat/chat_service.dart';
import 'package:myapp/splash_screen/splashscreen.dart';
import 'package:get_storage/get_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  
  // Initialize Firebase
  try {
    print('🔥 [Main] Initializing Firebase...');
    await Firebase.initializeApp();
    print('✅ [Main] Firebase initialized successfully');
  } catch (e) {
    print('❌ [Main] Firebase initialization error: $e');
  }
  
  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://qdsmsowxrbuclaekebna.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFkc21zb3d4cmJ1Y2xhZWtlYm5hIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM0MDM4OTYsImV4cCI6MjA3ODk3OTg5Nn0.K9B_4Ie2tbMZwF409lljPTgZ7piMpkUc6fZ7ZNa1c5s',
  );
  
  // Initialize notification services
  try {
    print('🔔 [Main] Initializing NotificationService...');
    await NotificationService().initialize();
    print('✅ [Main] NotificationService initialized');
  } catch (e) {
    print('❌ [Main] NotificationService error: $e');
  }
  
  try {
    print('🔔 [Main] Initializing FCMService...');
    await FCMService().initialize();
    print('✅ [Main] FCMService initialized');
  } catch (e) {
    print('❌ [Main] FCMService error: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _requestNotificationPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Track app foreground/background state for notifications
    // resumed = app is active and visible
    // paused = app is in background (this is when we want notifications)
    final isInForeground = state == AppLifecycleState.resumed;
    print('📱 App lifecycle changed: $state (foreground: $isInForeground)');
    
    // Notify ChatService about app state change
    try {
      ChatService().setAppForegroundState(isInForeground);
    } catch (e) {
      print('Error updating ChatService state: $e');
    }
  }

  Future<void> _requestNotificationPermissions() async {
    try {
      await NotificationService().requestPermissions();
    } catch (e) {
      print('Error requesting notification permissions: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      initialBinding: BindingsBuilder(() {
        Get.put(CartController());
        Get.put(UserService());
      }),
      title: 'Style On',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        visualDensity: VisualDensity.adaptivePlatformDensity,
        fontFamily: 'Urbanist',
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
        ),
      ),
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}
