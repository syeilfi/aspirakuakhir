import 'package:flutter/material.dart';

import 'daftar_tugas.dart';
import 'ubah_status.dart';

/// Halaman Detail Laporan (Petugas)
///
/// Foto bukti: simpan gambar di `assets/images/foto_bukti.jpg`
/// lalu daftarkan di pubspec.yaml:
///   flutter:
///     assets:
///       - assets/images/
class DetailLaporan extends StatelessWidget {
  final Pengaduan? data;

  const DetailLaporan({super.key, this.data});

  // ====== WARNA ======
  static const Color navy = Color(0xFF243A9B);
  static const Color blue = Color(0xFF3368A0);
  static const Color labelBlue = Color(0xFF2F63A0);
  static const Color textDark = Color(0xFF333333);
  static const Color cardBg = Color(0xFFF3F8F8);
  static const Color cardBorder = Color(0xFFBFD0D0);
  static const Color iconCircle = Color(0xFFB0CFDF);
  static const Color glyphNavy = Color(0xFF1F3A8F);
  static const Color badgeBg = Color(0xFFA9CCE0);
  static const Color badgeBorder = Color(0xFF4F7DAF);
  static const Color badgeText = Color(0xFF2F5F9E);

  @override
  Widget build(BuildContext context) {
    final d = data ?? Pengaduan.contohDesain;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(30, 40, 30, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(context),
              const SizedBox(height: 38),
              _buildCard(d),
              const SizedBox(height: 28),
              _buildButton(context, d),
            ],
          ),
        ),
      ),
    );
  }

  // ================= TOP BAR =================
  Widget _buildTopBar(BuildContext context) {
    return SizedBox(
      height: 30,
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: const Icon(Icons.arrow_back, size: 28, color: navy),
          ),
          const SizedBox(width: 16),
          const Text(
            'Detail Laporan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: navy,
            ),
          ),
        ],
      ),
    );
  }

  // ================= CARD =================
  Widget _buildCard(Pengaduan d) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: cardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(d),
          const SizedBox(height: 7),
          // garis pemisah
          Container(
            height: 1,
            margin: const EdgeInsets.only(right: 13),
            color: const Color(0xFFC9D5D5),
          ),
          const SizedBox(height: 11),
          Padding(
            padding: const EdgeInsets.fromLTRB(25, 0, 14, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Informasi Pengaduan',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 10),
                _row('Kategori :', d.kategori),
                const SizedBox(height: 8),
                _row('Deskripsi :', d.deskripsi),
                const SizedBox(height: 14),
                _buildFoto(d),
                const SizedBox(height: 26),
                Row(
                  children: [
                    _label('Dikirim Oleh :'),
                    const SizedBox(width: 10),
                    Text(
                      d.pengirim,
                      style: const TextStyle(
                        fontSize: 12,
                        color: textDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardHeader(Pengaduan d) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 7, 14, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 51,
            height: 51,
            decoration: const BoxDecoration(
              color: iconCircle,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: JenisBarangIcon(jenis: d.jenis, size: 30, color: glyphNavy),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: SizedBox(
              height: 51,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      d.judul,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: blue,
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              d.kategori,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF1A1A1A),
                                height: 1.1,
                              ),
                            ),
                            Text(
                              d.tanggal,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A1A1A),
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        constraints: const BoxConstraints(minWidth: 68),
                        height: 19,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: badgeBorder, width: 1),
                        ),
                        child: Text(
                          d.status.label,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: badgeText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String t) => Text(
        t,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: labelBlue,
        ),
      );

  Widget _row(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 64, child: _label(label)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: textDark,
              height: 1.15,
            ),
          ),
        ),
      ],
    );
  }

  // ================= FOTO BUKTI =================
  Widget _buildFoto(Pengaduan d) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 77, child: _label('Foto Bukti :')),
        ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(
            width: 140,
            height: 81,
            child: Image.asset(
              d.fotoAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFFD9D2C6),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.image_outlined,
                  size: 30,
                  color: Color(0xFF8E8678),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ================= BUTTON =================
  Widget _buildButton(BuildContext context, Pengaduan d) {
    return Container(
      width: double.infinity,
      height: 30,
      decoration: BoxDecoration(
        color: blue,
        borderRadius: BorderRadius.circular(7),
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
          borderRadius: BorderRadius.circular(7),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => UbahStatus(data: d),
              ),
            );
          },
          child: const Center(
            child: Text(
              'Ubah Status Pengaduan',
              style: TextStyle(
                fontSize: 13.5,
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