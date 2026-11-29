
import 'package:aspiraku/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'daftar_tugas.dart';

/// Halaman konfirmasi setelah menekan "Simpan" di halaman Ubah Status Laporan.
class PetugasKonfirmasiPage extends StatelessWidget {
  final String statusBaru;

  const PetugasKonfirmasiPage({
    super.key,
    this.statusBaru = 'Diproses',
  });

  // ====== WARNA ======
  static const Color navyButton = Color(0xFF22348B);

  // ====== UKURAN GAMBAR ======
  static const double kGambarLebar = 0.55;

  void _kembaliKeDaftar(BuildContext context) {
  final status = statusBaru.toLowerCase();

  final int filterAwal;

  if (status.contains('selesai')) {
    filterAwal = 2;
  } else if (status.contains('proses')) {
    filterAwal = 1;
  } else {
    filterAwal = 0;
  }

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      settings: const RouteSettings(
        name: '/petugas/daftar-tugas',
      ),
      builder: (_) => DaftarTugas(filterAwal: filterAwal),
    ),
    (route) => route.isFirst,
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          final h = c.maxHeight;
          final s = w / 360;

          final gambar = w * kGambarLebar;

          return Stack(
            children: [
              // Gelombang bawah
              const Positioned.fill(
                child: CustomPaint(
                  painter: _WavePainter(),
                ),
              ),

              // Gambar centang
              Positioned(
                top: h * 0.3325 - gambar / 2,
                left: (w - gambar) / 2,
                width: gambar,
                height: gambar,
                child: Transform.scale(
                  scale: 1.7,
                  child: Image.asset(
                    'assets/images/centang_berhasil.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              // Judul
              Positioned(
                top: h * 0.579 - 14 * s,
                left: 0,
                right: 0,
                child: Text(
                  'Tindakan Berhasil!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.biru,
                    fontSize: 20 * s,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Pesan
              Positioned(
                top: h * 0.686 - 17 * s,
                left: 0,
                right: 0,
                child: Text(
                  'Status laporan berhasil diperbarui\nmenjadi $statusBaru.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 11 * s,
                    height: 1.5,
                  ),
                ),
              ),

              // Tombol kembali
              Positioned(
                top: h * 0.735 - 19 * s,
                left: w * 0.15,
                right: w * 0.15,
                height: 32 * s,
                child: _buildButton(context, s),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildButton(BuildContext context, double s) {
    return Container(
      decoration: BoxDecoration(
        color: navyButton,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 4,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _kembaliKeDaftar(context),
          child: Center(
            child: Text(
              'Kembali ke Daftar petugas',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13 * s,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================================================
// Gelombang di bagian bawah halaman
// ======================================================================
class _WavePainter extends CustomPainter {
  const _WavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final top = size.height * 0.82;
    final rh = size.height - top;

    double y(double f) => top + rh * f;

    // Biru muda (belakang)
    final light = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, y(0.70))
      ..cubicTo(
        w * 0.18, y(0.62),
        w * 0.32, y(0.10),
        w * 0.55, y(0.02),
      )
      ..cubicTo(
        w * 0.75, y(0.00),
        w * 0.88, y(0.18),
        w, y(0.28),
      )
      ..lineTo(w, size.height)
      ..close();

    // Biru tua (depan)
    final dark = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, y(0.88))
      ..cubicTo(
        w * 0.20, y(0.90),
        w * 0.35, y(0.55),
        w * 0.62, y(0.35),
      )
      ..cubicTo(
        w * 0.80, y(0.22),
        w * 0.92, y(0.30),
        w, y(0.40),
      )
      ..lineTo(w, size.height)
      ..close();

    canvas.drawPath(
      light,
      Paint()..color = const Color(0xFF66A5C2),
    );

    canvas.drawPath(
      dark,
      Paint()..color = const Color(0xFF3753A0),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
