
import 'package:flutter/material.dart';

class DetailLaporanAdmin extends StatelessWidget {
  final Map<String, dynamic> data;

  const DetailLaporanAdmin({
    super.key,
    required this.data,
  });

  static const Color biru = Color(0xFF293B95);
  static const Color biruMuda = Color(0xFF65A9C3);
  static const Color kuning = Color(0xFFFFC928);
  static const Color latar = Color(0xFFF2F7F7);

  String ambilData(String key, [String fallback = '-']) {
    final value = data[key];

    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  String get status {
    final nilai = ambilData('status', 'Menunggu');

    if (nilai == 'Proses') return 'Diproses';

    return nilai;
  }

  Color warnaStatus() {
    switch (status) {
      case 'Menunggu':
        return const Color(0xFF91C2D2);
      case 'Selesai':
        return const Color(0xFF42D65C);
      default:
        return const Color(0xFFE8B443);
    }
  }

  @override
  Widget build(BuildContext context) {
    final foto = ambilData('foto_url', ambilData('foto', ''));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back,
            color: biru,
            size: 21,
          ),
        ),
        title: const Text(
          'Detail Pengaduan',
          style: TextStyle(
            color: biru,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Stack(
        children: [
          // GELOMBANG DI BAGIAN BAWAH
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: gelombangBawah(),
            ),
          ),

          // KONTEN HALAMAN
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                cardInformasi(foto),

                const SizedBox(height: 20),

                const Text(
                  'Riwayat Status',
                  style: TextStyle(
                    color: biru,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                riwayatStatus(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // CARD INFORMASI PENGADUAN
  Widget cardInformasi(String foto) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFFD7E0E0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // JUDUL DAN STATUS
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  ambilData('judul', 'Pengaduan Siswa'),
                  style: const TextStyle(
                    color: biru,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 7),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: warnaStatus(),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          barisInformasi('Nama Siswa', ambilData('nama_siswa')),
          barisInformasi('Kategori', ambilData('kategori')),
          barisInformasi('Lokasi', ambilData('lokasi')),
          barisInformasi('Tanggal', ambilData('tanggal')),

          const SizedBox(height: 12),

          const Text(
            'Deskripsi',
            style: TextStyle(
              color: biru,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            ambilData(
              'deskripsi',
              'Belum ada deskripsi pengaduan.',
            ),
            style: const TextStyle(
              fontSize: 10,
              color: Colors.black87,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            'Foto / Bukti',
            style: TextStyle(
              color: biru,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Container(
            width: 150,
            height: 110,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8E8),
              borderRadius: BorderRadius.circular(9),
            ),
            clipBehavior: Clip.antiAlias,
            child: foto.isEmpty
                ? const Center(
                    child: Icon(
                      Icons.image_outlined,
                      color: biruMuda,
                      size: 35,
                    ),
                  )
                : Image.network(
                    foto,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: biruMuda,
                          size: 35,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // BARIS INFORMASI
  Widget barisInformasi(String label, String isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 85,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.black54,
              ),
            ),
          ),

          const Text(
            ':',
            style: TextStyle(fontSize: 10),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              isi,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // DATA RIWAYAT BERDASARKAN STATUS
  // HANYA JUDUL DAN TANGGAL
  List<Map<String, dynamic>> dataRiwayat() {
    final hasil = <Map<String, dynamic>>[
      {
        'judul': 'Pengaduan terkirim',
        'tanggal': ambilData('tanggal'),
        'warna': const Color(0xFF42B883),
      },
    ];

    if (status == 'Menunggu') {
      hasil.add({
        'judul': 'Menunggu penanganan',
        'tanggal': ambilData(
          'tanggal_verifikasi',
          'Menunggu',
        ),
        'warna': kuning,
      });
    }

    if (status == 'Diproses' || status == 'Selesai') {
      hasil.add({
        'judul': 'Menunggu penanganan',
        'tanggal': ambilData(
          'tanggal_penugasan',
          'Informasi belum tersedia',
        ),
        'warna': kuning,
      });

      hasil.add({
        'judul': 'Sedang diproses',
        'tanggal': ambilData(
          'tanggal_diproses',
          'Informasi belum tersedia',
        ),
        'warna': biruMuda,
      });
    }

    if (status == 'Selesai') {
      hasil.add({
        'judul': 'Pengaduan selesai',
        'tanggal': ambilData(
          'tanggal_selesai',
          'Informasi belum tersedia',
        ),
        'warna': const Color(0xFF42B883),
      });
    }

    return hasil;
  }

  // RIWAYAT STATUS
  Widget riwayatStatus() {
    final riwayat = dataRiwayat();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFDDE5E5),
        ),
      ),
      child: Column(
        children: List.generate(
          riwayat.length,
          (index) {
            final item = riwayat[index];
            final terakhir = index == riwayat.length - 1;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // TITIK DAN GARIS TIMELINE
                SizedBox(
                  width: 18,
                  child: Column(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: item['warna'] as Color,
                          shape: BoxShape.circle,
                        ),
                      ),

                      if (!terakhir)
                        Container(
                          width: 2,
                          height: 45,
                          color: const Color(0xFFD9E1E1),
                        ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // JUDUL DAN TANGGAL SAJA
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 17),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item['judul'] as String,
                            style: const TextStyle(
                              color: biru,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(width: 5),

                        Text(
                          item['tanggal'] as String,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 8,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // GELOMBANG BAWAH
  Widget gelombangBawah() {
    return SizedBox(
      height: 55,
      child: Stack(
        children: [
          ClipPath(
            clipper: GelombangKedua(),
            child: Container(
              color: const Color(0xFF65A9C3),
            ),
          ),

          ClipPath(
            clipper: GelombangPertama(),
            child: Container(
              color: biru,
            ),
          ),
        ],
      ),
    );
  }
}

// CLIPPER GELOMBANG
class GelombangPertama extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(0, 25);
    path.quadraticBezierTo(
      size.width * 0.25,
      0,
      size.width * 0.5,
      22,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      45,
      size.width,
      15,
    );

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class GelombangKedua extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(0, 12);
    path.quadraticBezierTo(
      size.width * 0.3,
      40,
      size.width * 0.6,
      12,
    );
    path.quadraticBezierTo(
      size.width * 0.8,
      -5,
      size.width,
      25,
    );

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
