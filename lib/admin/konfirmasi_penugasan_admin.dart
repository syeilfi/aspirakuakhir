import 'package:flutter/material.dart';
import 'daftar_pengaduan.dart';

class KonfirmasiPenugasanAdmin extends StatelessWidget {
  const KonfirmasiPenugasanAdmin({super.key});

  final Color biru = const Color(0xFF293B95);
  final Color biruMuda = const Color(0xFF65A9C3);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
  child: SingleChildScrollView(
    padding: const EdgeInsets.symmetric(
      horizontal: 28,
      vertical: 30,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
       SizedBox(
  width: 220,
  height: 220,
  child: Transform.scale(
    scale: 2.5,
    child: Image.asset(
      'assets/images/centang_berhasil.png',
      fit: BoxFit.contain,
    ),
  ),
),

        const SizedBox(height: 15),

        Text(
          'Laporan Diterima',
          style: TextStyle(
            color: biru,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        const Text(
          'Pengaduan telah berhasil ditugaskan '
          'kepada petugas yang sesuai.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.black87,
            fontSize: 12,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 35),

        SizedBox(
          width: double.infinity,
          height: 45,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      const DaftarPengaduan(),
                ),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF356DA5),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            child: const Text(
              'Kembali ke Daftar Pengaduan',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    ),
  ),
),

            // Hiasan gelombang bagian bawah
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: SizedBox(
                  height: 85,
                  child: Stack(
                    children: [
                      CustomPaint(
                        size: const Size(double.infinity, 85),
                        painter: GelombangPainter(
                          warna: biruMuda,
                          tinggi: 15,
                        ),
                      ),
                      CustomPaint(
                        size: const Size(double.infinity, 85),
                        painter: GelombangPainter(
                          warna: biru,
                          tinggi: 28,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GelombangPainter extends CustomPainter {
  final Color warna;
  final double tinggi;

  GelombangPainter({
    required this.warna,
    required this.tinggi,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = warna
      ..style = PaintingStyle.fill;

    final path = Path();

    path.moveTo(0, size.height * 0.55 + tinggi);

    path.quadraticBezierTo(
      size.width * 0.20,
      size.height * 0.10 + tinggi,
      size.width * 0.42,
      size.height * 0.55 + tinggi,
    );

    path.quadraticBezierTo(
      size.width * 0.65,
      size.height * 0.95 + tinggi,
      size.width,
      size.height * 0.30 + tinggi,
    );

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant GelombangPainter oldDelegate) {
    return oldDelegate.warna != warna ||
        oldDelegate.tinggi != tinggi;
  }
}