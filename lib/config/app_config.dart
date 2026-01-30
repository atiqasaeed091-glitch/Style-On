class AppConfig {
  // Gemini API Configuration
  // Get your API key from: https://aistudio.google.com/app/apikey
  static const String geminiApiKey = 'AIzaSyDMoofRXpwy723XcrM7bBi_cCHaoJUrAP0';
  
  // Using Nano Banana Pro (Gemini 3 Pro Image Preview) for professional image generation
  // Alternative: 'gemini-2.5-flash-image' (Nano Banana) for faster generation
  static const String imagenModel = 'gemini-3-pro-image-preview';
  static const String geminiBaseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  
  // Other API configurations can go here
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_KEY';
  
  /// Check if Gemini API is configured
  static bool get isGeminiConfigured {
    return geminiApiKey.isNotEmpty && 
           geminiApiKey != 'YOUR_GEMINI_API_KEY_HERE';
  }
}
