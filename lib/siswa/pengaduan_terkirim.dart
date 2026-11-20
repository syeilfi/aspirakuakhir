
import 'package:flutter/material.dart';

class PengaduanTerkirim extends StatelessWidget {
  const PengaduanTerkirim({super.key});

  @override
  Widget build(BuildContext context) {
    const Color biru = Color(0xFF35699F);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                height: 65,
                width: double.infinity,
                child: CustomPaint(
                  painter: GelombangPainter(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  // Gambar centang dibuat langsung dengan kode Flutter.
                  Image.asset(
                    'assets/images/centang_berhasil.png',
                    width: 200,
                    height: 200,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    'Pengaduan Berhasil\nTerkirim',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: biru,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),
                  const Text(
                    'Terima kasih, laporan kamu telah dikirim.\nSedang menunggu pemrosesan admin.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        // Nanti diarahkan ke halaman Riwayat Pengaduan.
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: biru,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      child: const Text(
                        'Lihat Riwayat',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: biru,
                        side: const BorderSide(color: Color(0xFFDCE5E8)),
                        backgroundColor: const Color(0xFFF5F8F9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      child: const Text('Kembali ke Beranda'),
                    ),
                  ),

                  const Spacer(flex: 3),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GelombangPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final biruMuda = Paint()..color = const Color(0xFF65A9C3);
    final biru = Paint()..color = const Color(0xFF35699F);

    final gelombangAtas = Path()
      ..moveTo(0, size.height * 0.55)
      ..quadraticBezierTo(
          size.width * 0.25, size.height * 0.05,
          size.width * 0.50, size.height * 0.55)
      ..quadraticBezierTo(
          size.width * 0.75, size.height * 1.05,
          size.width, size.height * 0.35)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final gelombangBawah = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
          size.width * 0.30, size.height * 0.25,
          size.width * 0.55, size.height * 0.75)
      ..quadraticBezierTo(
          size.width * 0.80, size.height * 1.15,
          size.width, size.height * 0.60)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(gelombangAtas, biruMuda);
    canvas.drawPath(gelombangBawah, biru);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
