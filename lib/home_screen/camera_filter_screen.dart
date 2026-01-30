import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:myapp/home_screen/hairstyle_result_screen.dart';
import 'dart:io';
import 'dart:ui';

class CameraFilterScreen extends StatefulWidget {
  const CameraFilterScreen({super.key});

  @override
  State<CameraFilterScreen> createState() => _CameraFilterScreenState();
}

class _CameraFilterScreenState extends State<CameraFilterScreen> {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  late PageController _pageController;
  int _selectedFilterIndex = 0;
  bool _isRearCamera = false;
  String _selectedGender = 'man'; // 'man' or 'women'
  FlashMode _flashMode = FlashMode.off;

  final Map<String, List<Map<String, String>>> _haircutData = {
    'man': [
      {'name': 'Original', 'image': ''},
      {'name': 'Buzz Cut', 'image': 'assets/haircuts/man/buzzcut.jpg'},
      {'name': 'Crew Cut', 'image': 'assets/haircuts/man/crewcut.jpg'},
      {'name': 'Fade', 'image': 'assets/haircuts/man/fade.jpg'},
      {'name': 'French Crop', 'image': 'assets/haircuts/man/frenchcrop.jpg'},
      {'name': 'Mullet', 'image': 'assets/haircuts/man/mullet.jpg'},
      {'name': 'Pompadour', 'image': 'assets/haircuts/man/pompadour.jpg'},
      {'name': 'Quiff', 'image': 'assets/haircuts/man/quiff.jpg'},
      {'name': 'Side Part', 'image': 'assets/haircuts/man/sidepart.jpg'},
      {'name': 'Undercut', 'image': 'assets/haircuts/man/undercut.jpg'},
    ],
    'women': [
      {'name': 'Original', 'image': ''},
      {'name': 'Beach Waves', 'image': 'assets/haircuts/women/beachwaves.jpg'},
      {'name': 'Blunt Cut', 'image': 'assets/haircuts/women/bluntcut.jpg'},
      {'name': 'Bob Cut', 'image': 'assets/haircuts/women/bobcut.jpg'},
      {'name': 'Braids', 'image': 'assets/haircuts/women/braids.jpg'},
      {'name': 'Curtain Bangs', 'image': 'assets/haircuts/women/curtain bangs.jpg'},
      {'name': 'Layered Cut', 'image': 'assets/haircuts/women/layeredcut.jpg'},
      {'name': 'Pixie Cut', 'image': 'assets/haircuts/women/pixie cut.jpg'},
      {'name': 'Shag Cut', 'image': 'assets/haircuts/women/shag cut.jpg'},
      {'name': 'Wolf Cut', 'image': 'assets/haircuts/women/wolfcut.jpg'},
    ],
  };

  List<Map<String, String>> get _currentFilters => _haircutData[_selectedGender]!;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.25, initialPage: _selectedFilterIndex);
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    final firstCamera = cameras.firstWhere(
      (camera) => camera.lensDirection == (_isRearCamera ? CameraLensDirection.back : CameraLensDirection.front),
      orElse: () => cameras.first,
    );

    _controller = CameraController(
      firstCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      _initializeControllerFuture = _controller!.initialize();
      if (mounted) setState(() {});
    } catch (e) {
      print('Camera Error: $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _toggleCamera() {
    _flashMode = FlashMode.off;
    setState(() {
      _isRearCamera = !_isRearCamera;
    });
    _initializeCamera();
  }

  Future<void> _toggleFlash() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    
    FlashMode nextMode;
    if (_flashMode == FlashMode.off) {
      nextMode = FlashMode.torch;
    } else {
      nextMode = FlashMode.off;
    }

    try {
      await _controller!.setFlashMode(nextMode);
      setState(() {
        _flashMode = nextMode;
      });
    } catch (e) {
      try {
        if (nextMode == FlashMode.torch) {
          await _controller!.setFlashMode(FlashMode.always);
          setState(() {
            _flashMode = FlashMode.always;
          });
        }
      } catch (e2) {
        print('Flash Error: $e2');
      }
    }
  }

  Future<void> _takePicture() async {
    try {
      await _initializeControllerFuture;
      
      final selectedFilter = _currentFilters[_selectedFilterIndex];
      final isOriginal = selectedFilter['image'] == '';

      final image = await _controller!.takePicture();

      // Automatically turn off flash after capture
      if (_flashMode != FlashMode.off) {
        await _controller!.setFlashMode(FlashMode.off);
        if (mounted) {
          setState(() {
            _flashMode = FlashMode.off;
          });
        }
      }
      
      if (!mounted) return;

      if (isOriginal) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DisplayPictureScreen(imagePath: image.path),
          ),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HairstyleResultScreen(
            userImagePath: image.path,
            hairstyleAssetPath: selectedFilter['image']!,
          ),
        ),
      );
    } catch (e) {
      print('Capture error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera Preview (Framed 3:4)
          Positioned.fill(
            child: Container(
              color: Colors.black,
              child: FutureBuilder<void>(
                future: _initializeControllerFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.done && _controller != null) {
                    return Center(
                      child: AspectRatio(
                        aspectRatio: 3 / 4, // Professional 4:3 in Portrait
                        child: ClipRect(
                          child: OverflowBox(
                            alignment: Alignment.center,
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: _controller!.value.previewSize?.height ?? 1,
                                height: _controller!.value.previewSize?.width ?? 1,
                                child: CameraPreview(_controller!),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  } else {
                    return const Center(child: CircularProgressIndicator(color: Colors.white));
                  }
                },
              ),
            ),
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            right: 20,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: _buildBlurCircle(const Icon(Icons.close, color: Colors.white, size: 28)),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: _toggleFlash,
                          child: _buildBlurCircle(
                            Icon(
                              (_flashMode == FlashMode.always || _flashMode == FlashMode.torch) 
                                ? Icons.flash_on 
                                : Icons.flash_off,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        GestureDetector(
                          onTap: _toggleCamera,
                          child: _buildBlurCircle(const Icon(Icons.cameraswitch_outlined, color: Colors.white, size: 24)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildGenderTab('man', 'Men'),
                          _buildGenderTab('women', 'Women'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    _currentFilters[_selectedFilterIndex]['name']!,
                    key: ValueKey('$_selectedGender-$_selectedFilterIndex'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      shadows: [Shadow(blurRadius: 10, color: Colors.black)],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                
                SizedBox(
                  height: 100,
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _selectedFilterIndex = index;
                      });
                    },
                    itemCount: _currentFilters.length,
                    itemBuilder: (context, index) {
                      return AnimatedBuilder(
                        animation: _pageController,
                        builder: (context, child) {
                          double value = 1.0;
                          if (_pageController.position.haveDimensions) {
                            value = (_pageController.page! - index).abs();
                            value = (1 - (value * 0.3)).clamp(0.7, 1.0);
                          } else if (index != _selectedFilterIndex) {
                            value = 0.7;
                          }

                          final filter = _currentFilters[index];
                          final isOriginal = filter['image'] == '';

                          return Center(
                            child: Transform.scale(
                              scale: value,
                              child: GestureDetector(
                                onTap: () {
                                  _pageController.animateToPage(
                                    index,
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.easeInOut,
                                  );
                                },
                                child: Container(
                                  width: 75,
                                  height: 75,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: index == _selectedFilterIndex ? 4 : 2,
                                    ),
                                    boxShadow: index == _selectedFilterIndex ? [
                                      BoxShadow(
                                        color: const Color(0xFFB8296D).withOpacity(0.5),
                                        blurRadius: 15,
                                        spreadRadius: 2,
                                      )
                                    ] : [],
                                  ),
                                  child: ClipOval(
                                    child: isOriginal 
                                      ? Container(
                                          color: Colors.black.withOpacity(0.3),
                                          child: const Icon(Icons.block, color: Colors.white, size: 30),
                                        )
                                      : Image.asset(
                                          filter['image']!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) => Container(
                                            color: Colors.grey,
                                            child: const Icon(Icons.image_not_supported, color: Colors.white),
                                          ),
                                        ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 30),
                
                GestureDetector(
                  onTap: _takePicture,
                  child: Container(
                    width: 85,
                    height: 85,
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 4),
                    ),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderTab(String gender, String label) {
    bool isSelected = _selectedGender == gender;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGender = gender;
          _selectedFilterIndex = 0;
          _pageController.jumpToPage(0);
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFB8296D) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildBlurCircle(Widget child) {
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}

class DisplayPictureScreen extends StatelessWidget {
  final String imagePath;
  const DisplayPictureScreen({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Preview', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Colors.green, size: 30),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        child: Image.file(
          File(imagePath),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
