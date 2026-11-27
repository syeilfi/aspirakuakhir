
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? timer;

  @override
  void initState() {
    super.initState();

    timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double lebar = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: GelombangPojok(),
            ),
          ),

          Positioned.fill(
            child: Transform.rotate(
              angle: math.pi,
              child: CustomPaint(
                painter: GelombangPojok(),
              ),
            ),
          ),

          Center(
            child: Image.asset(
              'assets/images/logo.png',
              width: lebar * 0.42,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

class GelombangPojok extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final biruMuda = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.72, 0)
      ..cubicTo(
        w * 0.68, h * 0.07,
        w * 0.56, h * 0.125,
        w * 0.445, h * 0.131,
      )
      ..cubicTo(
        w * 0.32, h * 0.17,
        w * 0.17, h * 0.29,
        0, h * 0.337,
      )
      ..close();

    final biruTua = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.558, 0)
      ..cubicTo(
        w * 0.53, h * 0.055,
        w * 0.42, h * 0.085,
        w * 0.31, h * 0.092,
      )
      ..cubicTo(
        w * 0.19, h * 0.13,
        w * 0.12, h * 0.24,
        0, h * 0.281,
      )
      ..close();

    canvas.drawPath(
      biruMuda,
      Paint()..color = const Color(0xFF66A5C2),
    );

    canvas.drawPath(
      biruTua,
      Paint()..color = const Color(0xFF3753A0),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
