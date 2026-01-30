import 'package:flutter/material.dart';

class SignUpSocial extends StatelessWidget {
  const SignUpSocial({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 30),
        Row(
          children: [
            Expanded(
              child: Divider(
                thickness: 1,
                color: Colors.grey[300],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Or continue with',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ),
            Expanded(
              child: Divider(
                thickness: 1,
                color: Colors.grey[300],
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SocialButton(
              isGoogle: true,
              onTap: () {
                // TODO: Implement Google signup
              },
            ),
            const SizedBox(width: 20),
            _SocialButton(
              isGoogle: false,
              onTap: () {
                // TODO: Implement Facebook signup
              },
            ),
          ],
        ),
        const SizedBox(height: 25),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Already have an account?"),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Log in',
                style: TextStyle(color: Color(0xFFAD1457)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  final bool isGoogle;
  final VoidCallback onTap;

  const _SocialButton({
    required this.isGoogle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: Center(
          child: isGoogle ? _buildGoogleIcon() : _buildFacebookIcon(),
        ),
      ),
    );
  }

  Widget _buildGoogleIcon() {
    return CustomPaint(
      size: const Size(28, 28),
      painter: _GoogleIconPainter(),
    );
  }

  Widget _buildFacebookIcon() {
    return const Icon(
      Icons.facebook,
      size: 32,
      color: Color(0xFF1877F2),
    );
  }
}

class _GoogleIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Google "G" path dimensions
    final width = size.width;
    final height = size.height;

    // Blue section (right side)
    final bluePath = Path()
      ..moveTo(width * 0.5, height * 0.23)
      ..lineTo(width * 0.93, height * 0.23)
      ..cubicTo(width * 0.93, height * 0.23, width * 0.93, height * 0.5, width * 0.93, height * 0.5)
      ..lineTo(width * 0.5, height * 0.5);
    paint.color = const Color(0xFF4285F4);
    canvas.drawPath(bluePath, paint);

    // Red section (top right arc)
    final redPath = Path()
      ..moveTo(width * 0.5, height * 0.23)
      ..cubicTo(width * 0.75, height * 0.23, width * 0.93, height * 0.35, width * 0.93, height * 0.5)
      ..lineTo(width * 0.93, height * 0.23)
      ..cubicTo(width * 0.93, height * 0.1, width * 0.73, 0, width * 0.5, 0)
      ..cubicTo(width * 0.27, 0, width * 0.07, height * 0.1, width * 0.07, height * 0.23);
    paint.color = const Color(0xFFEA4335);
    canvas.drawPath(redPath, paint);

    // Yellow section (bottom left)
    final yellowPath = Path()
      ..moveTo(width * 0.07, height * 0.77)
      ..cubicTo(width * 0.07, height * 0.9, width * 0.27, height, width * 0.5, height)
      ..lineTo(width * 0.5, height * 0.5)
      ..lineTo(width * 0.07, height * 0.5);
    paint.color = const Color(0xFFFBBC05);
    canvas.drawPath(yellowPath, paint);

    // Green section (left side)
    final greenPath = Path()
      ..moveTo(width * 0.07, height * 0.23)
      ..lineTo(width * 0.07, height * 0.77)
      ..lineTo(width * 0.5, height * 0.5)
      ..lineTo(width * 0.5, height * 0.23);
    paint.color = const Color(0xFF34A853);
    canvas.drawPath(greenPath, paint);

    // Blue center rectangle
    paint.color = const Color(0xFF4285F4);
    canvas.drawRect(
      Rect.fromLTWH(width * 0.5, height * 0.23, width * 0.43, height * 0.27),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
