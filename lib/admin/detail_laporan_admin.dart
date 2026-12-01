
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DetailLaporanAdmin extends StatefulWidget {
  final Map<String, dynamic> data;

  const DetailLaporanAdmin({
    super.key,
    required this.data,
  });

  @override
  State<DetailLaporanAdmin> createState() =>
      _DetailLaporanAdminState();
}

class _DetailLaporanAdminState extends State<DetailLaporanAdmin> {
  static const Color biru = Color(0xFF293B95);
  static const Color biruMuda = Color(0xFF65A9C3);
  static const Color kuning = Color(0xFFFFC928);
  static const Color latar = Color(0xFFF2F7F7);

  final supabase = Supabase.instance.client;

  late Future<List<Map<String, dynamic>>> futureRiwayat;
  late Future<String?> futureFoto;
  late Future<String?> futureFotoPetugas;

  // IDENTITAS SISWA
  bool isAnonim = false;
  bool identitasTerbuka = false;
  bool sedangMemuatIdentitas = true;
  String namaSiswa = 'Memuat...';

  @override
  void initState() {
    super.initState();

    debugPrint('===== DETAIL PENGADUAN ADMIN =====');
    debugPrint('ID: ${widget.data['id_pengaduan']}');

    futureRiwayat = ambilRiwayat();
    futureFoto = ambilFoto();
    futureFotoPetugas = ambilFotoPetugas();

    // Ambil status anonim langsung dari Supabase.
    muatIdentitasAwal();
  }

  Map<String, dynamic> get data => widget.data;

  String ambilData(String key, [String fallback = '-']) {
    final value = data[key];

    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  // =======================================================
  // MEMUAT IDENTITAS AWAL DARI SUPABASE
  // =======================================================

  bool ubahKeBool(dynamic nilai) {
    return nilai == true ||
        nilai.toString().toLowerCase() == 'true' ||
        nilai.toString() == '1';
  }

  Future<void> muatIdentitasAwal() async {
    final idPengaduan = data['id_pengaduan'];

    if (idPengaduan == null) {
      if (!mounted) return;

      setState(() {
        namaSiswa = 'Identitas tidak tersedia';
        sedangMemuatIdentitas = false;
      });
      return;
    }

    try {
      final hasil = await supabase
          .from('pengaduan')
          .select(
            'id_siswa, is_anonim, identitas_admin_terbuka',
          )
          .eq('id_pengaduan', idPengaduan)
          .maybeSingle();

      if (hasil == null) {
        throw Exception('Data pengaduan tidak ditemukan.');
      }

      final bool anonim = ubahKeBool(hasil['is_anonim']);

      final bool terbuka =
          ubahKeBool(hasil['identitas_admin_terbuka']);

      String nama = 'Anonim';

      // Nama hanya diambil jika laporan bukan anonim
      // atau identitas sudah dibuka oleh Admin.
      if (!anonim || terbuka) {
        final idSiswa = hasil['id_siswa'];

        if (idSiswa != null) {
          final siswa = await supabase
              .from('siswa')
              .select('nama_siswa')
              .eq('id_siswa', idSiswa)
              .maybeSingle();

          nama = siswa?['nama_siswa']?.toString() ?? '-';

          if (nama.trim().isEmpty) {
            nama = '-';
          }
        } else {
          nama = '-';
        }
      }

      if (!mounted) return;

      setState(() {
        isAnonim = anonim;
        identitasTerbuka = anonim && terbuka;
        namaSiswa = nama;
        sedangMemuatIdentitas = false;
      });

      debugPrint('ANONIM: $isAnonim');
      debugPrint('IDENTITAS ADMIN TERBUKA: $identitasTerbuka');
      debugPrint('NAMA YANG DITAMPILKAN: $namaSiswa');
    } catch (e) {
      debugPrint('Gagal memuat identitas Admin: $e');

      if (!mounted) return;

      setState(() {
        namaSiswa = 'Identitas tidak dapat dimuat';
        sedangMemuatIdentitas = false;
      });
    }
  }

  // =======================================================
  // LIHAT / SEMBUNYIKAN IDENTITAS SISWA
  // =======================================================

  Future<void> toggleIdentitas() async {
    final idPengaduan = data['id_pengaduan'];

    if (idPengaduan == null || sedangMemuatIdentitas) {
      return;
    }

    final nextValue = !identitasTerbuka;

    setState(() {
      sedangMemuatIdentitas = true;
    });

    try {
      String namaBaru = 'Anonim';

      if (nextValue) {
        // Ambil ID siswa dari tabel pengaduan.
        final hasil = await supabase
            .from('pengaduan')
            .select('id_siswa')
            .eq('id_pengaduan', idPengaduan)
            .maybeSingle();

        if (hasil == null || hasil['id_siswa'] == null) {
          throw Exception('Data siswa tidak ditemukan.');
        }

        // Ambil nama asli siswa.
        final siswa = await supabase
            .from('siswa')
            .select('nama_siswa')
            .eq('id_siswa', hasil['id_siswa'])
            .maybeSingle();

        if (siswa == null) {
          throw Exception('Nama siswa tidak ditemukan.');
        }

        namaBaru = siswa['nama_siswa']?.toString() ?? 'Anonim';

        if (namaBaru.trim().isEmpty) {
          namaBaru = 'Anonim';
        }
      }

      // Update khusus identitas Admin.
      await supabase
          .from('pengaduan')
          .update({
            'identitas_admin_terbuka': nextValue,
          })
          .eq('id_pengaduan', idPengaduan);

      if (!mounted) return;

      setState(() {
        identitasTerbuka = nextValue;
        namaSiswa = namaBaru;
        sedangMemuatIdentitas = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nextValue
                ? 'Identitas siswa berhasil ditampilkan.'
                : 'Identitas siswa berhasil disembunyikan.',
          ),
        ),
      );
    } catch (e) {
      debugPrint('Gagal mengubah identitas Admin: $e');

      if (!mounted) return;

      setState(() {
        sedangMemuatIdentitas = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah identitas: $e'),
        ),
      );
    }
  }

  // =======================================================
  // TAMPILAN IDENTITAS SISWA
  // =======================================================

  Widget tampilanIdentitas() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                width: 85,
                child: Text(
                  'Nama Siswa',
                  style: TextStyle(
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
                  namaSiswa,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),

          if (isAnonim && !sedangMemuatIdentitas) ...[
            const SizedBox(height: 9),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: sedangMemuatIdentitas
                    ? null
                    : toggleIdentitas,
                icon: Icon(
                  identitasTerbuka
                      ? Icons.visibility_off
                      : Icons.visibility,
                  size: 17,
                ),
                label: Text(
                  identitasTerbuka
                      ? 'Sembunyikan Identitas'
                      : 'Lihat Identitas',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: biru,
                  side: const BorderSide(
                    color: Color(0xFFD1DCDC),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =======================================================
  // STATUS PENGADUAN
  // =======================================================

  String get status {
    final nilai = ambilData(
      'status',
      ambilData('status_saat_ini', 'Menunggu'),
    ).toLowerCase();

    if (nilai == 'proses' || nilai == 'diproses') {
      return 'Diproses';
    }

    if (nilai == 'selesai') {
      return 'Selesai';
    }

    return 'Menunggu';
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

  String formatTanggal(dynamic nilai) {
    if (nilai == null || nilai.toString().isEmpty) {
      return '-';
    }

    try {
      final tanggal = DateTime.parse(nilai.toString()).toLocal();

      final hari = tanggal.day.toString().padLeft(2, '0');
      final bulan = tanggal.month.toString().padLeft(2, '0');
      final tahun = tanggal.year;

      return '$hari-$bulan-$tahun';
    } catch (_) {
      return nilai.toString();
    }
  }

  // =======================================================
  // MEMBUAT SIGNED URL FOTO DARI STORAGE
  // =======================================================

  Future<String?> buatSignedUrl(String pathFoto) async {
    String path = pathFoto.trim();

    if (path.isEmpty || path == '-') {
      return null;
    }

    if (path.startsWith('http://') ||
        path.startsWith('https://')) {
      return path;
    }

    if (path.startsWith('bukti-pengaduan/')) {
      path = path.replaceFirst('bukti-pengaduan/', '');
    }

    path = path.replaceFirst(RegExp(r'^/'), '');

    try {
      final url = await supabase.storage
          .from('bukti-pengaduan')
          .createSignedUrl(path, 3600);

      return url;
    } catch (e) {
      debugPrint('Gagal membuat signed URL: $e');
      debugPrint('Path foto: $path');
      return null;
    }
  }

  // =======================================================
  // FOTO ASLI DARI SISWA
  // =======================================================

  Future<String?> ambilFoto() async {
    final foto =
        data['foto']?.toString().trim().isNotEmpty == true
            ? data['foto'].toString().trim()
            : data['foto_bukti']?.toString().trim() ?? '';

    if (foto.isEmpty || foto == '-') {
      debugPrint('Foto asli Siswa tidak tersedia.');
      return null;
    }

    try {
      final url = await buatSignedUrl(foto);

      debugPrint('SIGNED URL FOTO SISWA: ${url != null}');
      return url;
    } catch (e) {
      debugPrint('Gagal mengambil foto Siswa: $e');
      return null;
    }
  }

  // =======================================================
  // FOTO BUKTI PENANGANAN DARI PETUGAS
  // =======================================================

  Future<String?> ambilFotoPetugas() async {
    final fotoPetugas =
        data['fotoBuktiPetugas']?.toString().trim().isNotEmpty == true
            ? data['fotoBuktiPetugas'].toString().trim()
            : data['bukti_path']?.toString().trim() ?? '';

    if (fotoPetugas.isEmpty || fotoPetugas == '-') {
      debugPrint('Petugas tidak mengirim foto bukti penanganan.');
      return null;
    }

    try {
      final url = await buatSignedUrl(fotoPetugas);

      debugPrint('SIGNED URL FOTO PETUGAS: ${url != null}');
      return url;
    } catch (e) {
      debugPrint('Gagal mengambil foto Petugas: $e');
      return null;
    }
  }

  // =======================================================
  // MENGAMBIL RIWAYAT STATUS DARI DATABASE
  // =======================================================

  Future<List<Map<String, dynamic>>> ambilRiwayat() async {
    try {
      final idPengaduan = data['id_pengaduan'];

      if (idPengaduan == null) {
        return [];
      }

      final response = await supabase
          .from('riwayat_pengaduan')
          .select('status, tanggal_pengaduan, catatan')
          .eq('id_pengaduan', idPengaduan)
          .order('tanggal_pengaduan', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Gagal mengambil riwayat: $e');
      rethrow;
    }
  }

  String judulRiwayat(String nilai) {
    final status = nilai.toLowerCase();

    if (status == 'menunggu') {
      return 'Pengaduan terkirim';
    }

    if (status == 'proses' || status == 'diproses') {
      return 'Sedang diproses';
    }

    if (status == 'selesai') {
      return 'Pengaduan selesai';
    }

    return nilai;
  }

  Color warnaRiwayat(String nilai) {
    final status = nilai.toLowerCase();

    if (status == 'menunggu') {
      return const Color(0xFF42B883);
    }

    if (status == 'proses' || status == 'diproses') {
      return biruMuda;
    }

    if (status == 'selesai') {
      return const Color(0xFF42D65C);
    }

    return kuning;
  }

  // =======================================================
  // BUILD UTAMA
  // =======================================================

  @override
  Widget build(BuildContext context) {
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
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: gelombangBawah(),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FutureBuilder<String?>(
                  future: futureFoto,
                  builder: (context, snapshotFoto) {
                    return FutureBuilder<String?>(
                      future: futureFotoPetugas,
                      builder: (context, snapshotPetugas) {
                        return cardInformasi(
                          foto: snapshotFoto.data,
                          fotoPetugas: snapshotPetugas.data,
                          sedangMemuatFoto:
                              snapshotFoto.connectionState ==
                                  ConnectionState.waiting,
                          sedangMemuatFotoPetugas:
                              snapshotPetugas.connectionState ==
                                  ConnectionState.waiting,
                        );
                      },
                    );
                  },
                ),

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

                FutureBuilder<List<Map<String, dynamic>>>(
                  future: futureRiwayat,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(
                            color: biru,
                          ),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return const Text(
                        'Riwayat status gagal dimuat.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.red,
                        ),
                      );
                    }

                    final riwayat = snapshot.data ?? [];

                    if (riwayat.isEmpty) {
                      return const Text(
                        'Belum ada riwayat status.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      );
                    }

                    return riwayatStatus(riwayat);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =======================================================
  // CARD INFORMASI PENGADUAN
  // =======================================================

  Widget cardInformasi({
    required String? foto,
    required String? fotoPetugas,
    required bool sedangMemuatFoto,
    required bool sedangMemuatFotoPetugas,
  }) {
    final bool adaFotoPetugas =
        data['fotoBuktiPetugas']?.toString().trim().isNotEmpty == true ||
        data['bukti_path']?.toString().trim().isNotEmpty == true;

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

          // NAMA SISWA + TOMBOL LIHAT IDENTITAS
          tampilanIdentitas(),

          barisInformasi(
            'Kategori',
            ambilData('kategori'),
          ),

          barisInformasi(
            'Lokasi',
            ambilData('lokasi'),
          ),

          barisInformasi(
            'Tanggal',
            formatTanggal(
              data['tanggal'] ?? data['tanggal_pengaduan'],
            ),
          ),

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
            'Foto Pengaduan Siswa',
            style: TextStyle(
              color: biru,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          tampilanFoto(
            foto,
            sedangMemuat: sedangMemuatFoto,
          ),

          if (adaFotoPetugas) ...[
            const SizedBox(height: 16),

            const Text(
              'Foto Bukti Penanganan',
              style: TextStyle(
                color: biru,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            tampilanFoto(
              fotoPetugas,
              sedangMemuat: sedangMemuatFotoPetugas,
            ),
          ],
        ],
      ),
    );
  }

  // =======================================================
  // TAMPILAN FOTO
  // =======================================================

  Widget tampilanFoto(
    String? foto, {
    required bool sedangMemuat,
  }) {
    return Container(
      width: 150,
      height: 110,
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8E8),
        borderRadius: BorderRadius.circular(9),
      ),
      clipBehavior: Clip.antiAlias,
      child: sedangMemuat
          ? const Center(
              child: CircularProgressIndicator(
                color: biru,
                strokeWidth: 2,
              ),
            )
          : foto == null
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
                    debugPrint('Gagal menampilkan foto: $error');

                    return const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: biruMuda,
                        size: 35,
                      ),
                    );
                  },
                ),
    );
  }

  // =======================================================
  // BARIS INFORMASI
  // =======================================================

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

  // =======================================================
  // RIWAYAT STATUS DARI DATABASE
  // =======================================================

  Widget riwayatStatus(List<Map<String, dynamic>> riwayat) {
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

            final statusRiwayat =
                item['status']?.toString() ?? 'Status';

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 18,
                  child: Column(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: warnaRiwayat(statusRiwayat),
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

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 17),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            judulRiwayat(statusRiwayat),
                            style: const TextStyle(
                              color: biru,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          formatTanggal(
                            item['tanggal_pengaduan'],
                          ),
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

  // =======================================================
  // GELOMBANG BAWAH
  // =======================================================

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

// =======================================================
// CLIPPER GELOMBANG
// =======================================================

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
