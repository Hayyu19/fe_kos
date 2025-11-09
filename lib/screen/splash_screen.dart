import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animation = CurvedAnimation(parent: _controller, curve: Curves.bounceOut);

    Future.delayed(const Duration(seconds: 4), () {
      Navigator.pushReplacementNamed(context, '/welcome');
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Ornamen lingkaran kanan atas
          Positioned(
            top: -size.width * 0.2,
            right: -size.width * 0.2,
            child: Container(
              width: size.width * 0.6,
              height: size.width * 0.6,
              decoration: BoxDecoration(
                color: const Color(0xFF1F41BB).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),

          // Ornamen garis kiri bawah
          Positioned(
            bottom: 0,
            left: 0,
            child: CustomPaint(
              size: Size(size.width * 0.6, size.width * 0.5),
              painter: BottomLeftLinesPainter(),
            ),
          ),

          // Konten utama
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleTransition(
                  scale: _animation,
                  child: Image.asset('assets/images/logokos.png',
                      width: size.width * 0.3),
                ),
                const SizedBox(height: 16),
                Text(
                  'PapiKos',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 🎨 Custom Painter untuk membuat garis geometris halus
class BottomLeftLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1F41BB).withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Garis vertikal kiri
    final path1 = Path()
      ..moveTo(size.width * 0.1, 0)
      ..lineTo(size.width * 0.1, size.height);
    canvas.drawPath(path1, paint);

    // Garis diagonal
    final path2 = Path()
      ..moveTo(size.width * 0.1, size.height * 0.3)
      ..lineTo(size.width * 0.8, size.height);
    canvas.drawPath(path2, paint);

    // Garis horizontal atas
    final path3 = Path()
      ..moveTo(size.width * 0.1, size.height * 0.3)
      ..lineTo(size.width * 0.6, size.height * 0.3);
    canvas.drawPath(path3, paint);

    // Sudut melengkung di kiri bawah
    final path4 = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(
        size.width * 0.2,
        size.height * 0.9,
        size.width * 0.25,
        size.height * 0.7,
      );
    canvas.drawPath(path4, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
