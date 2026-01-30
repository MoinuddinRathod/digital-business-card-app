import 'package:flutter/material.dart';

class ExitAppDialog extends StatelessWidget {
  final VoidCallback onExit;

  const ExitAppDialog({Key? key, required this.onExit}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Close button
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(false),
                icon: const Icon(Icons.close, color: Colors.grey),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ),

            const SizedBox(height: 10),

            // Illustration
            Container(
              height: 180,
              child: CustomPaint(
                size: const Size(300, 180),
                painter: ExitAppIllustrationPainter(),
              ),
            ),

            const SizedBox(height: 30),

            // Title
            const Text(
              'Are you sure',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D3142),
              ),
            ),

            const SizedBox(height: 4),

            const Text(
              'you want to exit the app?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D3142),
              ),
            ),

            const SizedBox(height: 12),

            // Subtitle
            const Text(
              'This action cannot be undone',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontWeight: FontWeight.w400,
              ),
            ),

            const SizedBox(height: 30),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      side: const BorderSide(
                        color: Color(0xFFE0E0E0),
                        width: 1.5,
                      ),
                    ),
                    child: const Text(
                      'BACK',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      onExit(); // Call the callback which closes dialog with true
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE57373),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'EXIT',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ExitAppIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Draw buildings in background
    paint.color = const Color(0xFFD6E5F5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(20, 40, 50, 80),
        const Radius.circular(4),
      ),
      paint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(80, 30, 45, 90),
        const Radius.circular(4),
      ),
      paint,
    );

    // Draw clouds
    paint.color = const Color(0xFFECF3FA);
    canvas.drawCircle(Offset(size.width * 0.5, 60), 20, paint);
    canvas.drawCircle(Offset(size.width * 0.55, 55), 18, paint);
    canvas.drawCircle(Offset(size.width * 0.6, 60), 22, paint);

    canvas.drawCircle(Offset(size.width * 0.75, 50), 16, paint);
    canvas.drawCircle(Offset(size.width * 0.8, 48), 14, paint);
    canvas.drawCircle(Offset(size.width * 0.85, 50), 18, paint);

    // Draw mobile phone
    paint.color = const Color(0xFFB3D4E8);
    final phoneRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.4, 70, 80, 100),
      const Radius.circular(12),
    );
    canvas.drawRRect(phoneRect, paint);

    // Phone screen
    paint.color = const Color(0xFF90C4E8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.4 + 8, 78, 64, 84),
        const Radius.circular(6),
      ),
      paint,
    );

    // Person body
    paint.color = const Color(0xFFE57373);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.43, 100, 35, 45),
        const Radius.circular(8),
      ),
      paint,
    );

    // Person head
    paint.color = const Color(0xFFFFDBCC);
    canvas.drawCircle(Offset(size.width * 0.45, 90), 16, paint);

    // Person hair
    paint.color = const Color(0xFF2D3142);
    final hairPath = Path();
    hairPath.addArc(
      Rect.fromCircle(center: Offset(size.width * 0.45, 85), radius: 18),
      3.14,
      3.14,
    );
    canvas.drawPath(hairPath, paint);

    // Person legs
    paint.color = const Color(0xFF4A5F7F);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.43, 145, 15, 30),
        const Radius.circular(4),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.43 + 20, 145, 15, 30),
        const Radius.circular(4),
      ),
      paint,
    );

    // Ground
    paint.color = const Color(0xFFE8F1F8);
    canvas.drawRect(Rect.fromLTWH(0, size.height - 5, size.width, 5), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
