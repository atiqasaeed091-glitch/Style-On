import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'package:myapp/config/app_config.dart';

/// Service for handling AI-powered hair style transfer using Nano Banana Pro
/// Uses Gemini 3 Pro Image Preview (aka Nano Banana Pro) for professional image generation and editing
class GeminiHairTransferService {
  // Get API key from configuration
  static String get _apiKey => AppConfig.geminiApiKey;
  static String get _baseUrl => AppConfig.geminiBaseUrl;
  static String get _model => AppConfig.imagenModel;
  
  /// Transfer hairstyle from source image to target image using Nano Banana Pro
  /// 
  /// [targetImagePath] - Path to the user's photo (person whose hair will be changed)
  /// [sourceImagePath] - Path to the hairstyle reference image
  /// [isAssetImage] - Whether the source image is from assets
  /// 
  /// Returns base64 encoded image data or null if failed
  Future<String?> transferHairstyle({
    required String targetImagePath,
    required String sourceImagePath,
    bool isAssetImage = false,
  }) async {
    try {
      // Prepare images
      final targetImageBytes = await File(targetImagePath).readAsBytes();
      final targetImageBase64 = base64Encode(targetImageBytes);
      
      String sourceImageBase64;
      if (isAssetImage) {
        final ByteData assetData = await rootBundle.load(sourceImagePath);
        final sourceImageBytes = assetData.buffer.asUint8List();
        sourceImageBase64 = base64Encode(sourceImageBytes);
      } else {
        final sourceImageBytes = await File(sourceImagePath).readAsBytes();
        sourceImageBase64 = base64Encode(sourceImageBytes);
      }
      
      // Construct the API URL for Nano Banana Pro
      final url = Uri.parse('$_baseUrl/models/$_model:generateContent?key=$_apiKey');
      
      // Create the request body for image generation and editing
      // Using Nano Banana Pro's image editing capabilities
      final requestBody = {
        "contents": [{
          "parts": [
            {
              "text": "Transfer the hairstyle from the second image onto the person in the first image. Keep the person's face, skin tone, and facial features exactly the same. Only change the hairstyle to match the style, color, length, and texture shown in the second image. Maintain the original photo quality and lighting."
            },
            {
              "inline_data": {
                "mime_type": "image/jpeg",
                "data": targetImageBase64
              }
            },
            {
              "inline_data": {
                "mime_type": "image/jpeg",
                "data": sourceImageBase64
              }
            }
          ]
        }],
        "generationConfig": {
          "responseModalities": ["IMAGE"],
          "imageConfig": {
            "aspectRatio": "1:1",
            "imageSize": "2K"
          }
        }
      };
      
      print('Sending hairstyle transfer request to Nano Banana Pro...');
      print('Model: $_model');
      
      // Make the API call
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        print('✅ Nano Banana Pro response received');
        
        // Extract generated image from response
        if (data['candidates'] != null && data['candidates'].length > 0) {
          final candidate = data['candidates'][0];
          if (candidate['content'] != null && candidate['content']['parts'] != null) {
            for (var part in candidate['content']['parts']) {
              // Responses may use either snake_case (inline_data/mime_type) or camelCase (inlineData/mimeType)
              final inlineData = part['inline_data'] ?? part['inlineData'];
              if (inlineData == null) continue;

              final mimeType = inlineData['mime_type'] ?? inlineData['mimeType'];
              final imageData = inlineData['data'];

              if (mimeType is String && mimeType.startsWith('image/') && imageData is String) {
                print('✅ Generated image received (mimeType: $mimeType, base64 length: ${imageData.length})');
                return imageData;
              }
            }
          }
        }
        
        print('⚠️ No image found in response');
        // Avoid printing huge base64 payloads in logs; keep it lightweight.
        print('Response keys: ${data is Map ? data.keys.toList() : data.runtimeType}');
        return null;
      } else {
        print('❌ Nano Banana Pro API Error: ${response.statusCode}');
        print('Response: ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ Error in hair transfer: $e');
      return null;
    }
  }
  
  /// Check if API key is configured
  bool isConfigured() {
    return AppConfig.isGeminiConfigured;
  }
}
