import 'package:flutter/material.dart';
import 'dart:math' as math;

class WavyProgressPainter extends CustomPainter {
  final double progress;
  final Color backgroundColor;
  final Color progressColor;

  WavyProgressPainter({
    required this.progress,
    required this.backgroundColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    // Draw background wave
    final backgroundPath = _createWavePath(size, 1.0);
    canvas.drawPath(backgroundPath, backgroundPaint);

    // Draw progress wave
    final progressPath = _createWavePath(size, progress);
    canvas.drawPath(progressPath, progressPaint);
  }

  Path _createWavePath(Size size, double progressValue) {
    final path = Path();
    final waveWidth = size.width * progressValue;
    final amplitude = 8.0;
    final frequency = 4.0;

    path.moveTo(0, size.height / 2);

    for (double x = 0; x <= waveWidth; x += 1) {
      final y = size.height / 2 +
          amplitude * math.sin((x / size.width) * frequency * 2 * math.pi);
      path.lineTo(x, y);
    }

    return path;
  }

  @override
  bool shouldRepaint(covariant WavyProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class ProgressIndicatorWidget extends StatefulWidget {
  final int completedItems;
  final int totalItems;

  const ProgressIndicatorWidget({
    super.key,
    required this.completedItems,
    required this.totalItems,
  });

  @override
  State<ProgressIndicatorWidget> createState() => _ProgressIndicatorWidgetState();
}

class _ProgressIndicatorWidgetState extends State<ProgressIndicatorWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  double _currentProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: widget.completedItems / widget.totalItems,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationController.forward();
  }

  @override
  void didUpdateWidget(ProgressIndicatorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.completedItems != widget.completedItems) {
      _animationController.reset();
      _animation = Tween<double>(
        begin: _currentProgress,
        end: widget.completedItems / widget.totalItems,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ));
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Setup your Profile',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 30,
                child: AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    _currentProgress = _animation.value;
                    return CustomPaint(
                      painter: WavyProgressPainter(
                        progress: _animation.value,
                        backgroundColor: const Color(0xFFE8E4F3),
                        progressColor: const Color(0xFF8B3A62),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${widget.completedItems}/${widget.totalItems}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
