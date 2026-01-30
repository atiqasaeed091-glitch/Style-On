import 'dart:ui';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:myapp/services/ai/gemini_hair_transfer_service.dart';

class HairstyleResultScreen extends StatefulWidget {
  final String userImagePath;
  final String hairstyleAssetPath;

  const HairstyleResultScreen({
    super.key,
    required this.userImagePath,
    required this.hairstyleAssetPath,
  });

  @override
  State<HairstyleResultScreen> createState() => _HairstyleResultScreenState();
}

class _HairstyleResultScreenState extends State<HairstyleResultScreen> {
  bool _isLoading = true;
  String? _resultImageBase64;
  String? _errorMessage;
  final GeminiHairTransferService _geminiService = GeminiHairTransferService();

  @override
  void initState() {
    super.initState();
    _processHairstyleTransfer();
  }

  Future<void> _processHairstyleTransfer() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _resultImageBase64 = null;
    });

    try {
      // Check if API key is configured
      if (!_geminiService.isConfigured()) {
        setState(() {
          _errorMessage = 'Please configure your Gemini API key in gemini_hair_transfer_service.dart';
          _isLoading = false;
        });
        return;
      }

      // Use Gemini service to transfer hairstyle
      final result = await _geminiService.transferHairstyle(
        targetImagePath: widget.userImagePath,
        sourceImagePath: widget.hairstyleAssetPath,
        isAssetImage: true, // The hairstyle is from assets
      );

      if (result != null) {
        setState(() {
          _resultImageBase64 = result;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to process hairstyle. The AI service may be unavailable.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ClipOval(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: Colors.white.withOpacity(0.2),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'AI Magic',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black,
              const Color(0xFF1A0B16),
              const Color(0xFF2D1121),
            ],
          ),
        ),
        child: Center(
          child: _isLoading
              ? _buildLoading()
              : _errorMessage != null
                  ? _buildError()
                  : _buildResult(),
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFB8296D).withOpacity(0.3)),
          ),
          child: const CircularProgressIndicator(
            color: Color(0xFFB8296D),
            strokeWidth: 3,
          ),
        ),
        const SizedBox(height: 30),
        const Text(
          'Processing Your New Look',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Our AI is working its magic...',
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Usually takes 10-20 seconds',
          style: TextStyle(
            color: Colors.white.withOpacity(0.4),
            fontSize: 13,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }


  Widget _buildError() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 60),
          const SizedBox(height: 20),
          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _isLoading = true;
                _errorMessage = null;
              });
              _processHairstyleTransfer();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB8296D),
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            ),
            child: const Text('Try Again', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildResult() {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: Container(
                margin: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFB8296D).withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    )
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.memory(
                    base64Decode(_resultImageBase64!),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Text('Failed to load image', style: TextStyle(color: Colors.white)),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(30.0),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text('Retake', style: TextStyle(color: Colors.white)),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    // Logic to save image
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB8296D),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text('Save Look', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
