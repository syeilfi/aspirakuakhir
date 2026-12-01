
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'profil_siswa.dart';
import 'detail_pengaduan.dart';
import 'widgets/bottom_nav_siswa.dart';
import '../constants/app_colors.dart';

class RiwayatPengaduan extends StatefulWidget {
  final String filterAwal;

  const RiwayatPengaduan({
    super.key,
    this.filterAwal = 'Semua',
  });

  @override
  State<RiwayatPengaduan> createState() => _RiwayatPengaduanState();
}

class _RiwayatPengaduanState extends State<RiwayatPengaduan> {
  int selectedIndex = 1;
  late String filterAktif;

  final Color biru = AppColors.biruTua;
  final supabase = Supabase.instance.client;

  List<DataPengaduan> daftarPengaduan = [];

  bool sedangMemuat = true;
  String? pesanError;

  @override
  void initState() {
    super.initState();
    filterAktif = widget.filterAwal;
    ambilPengaduan();
  }

  // =======================================================
  // MENGAMBIL DATA PENGADUAN DAN TANGGAPAN SISWA
  // =======================================================

  Future<void> ambilPengaduan() async {
    if (mounted) {
      setState(() {
        sedangMemuat = true;
        pesanError = null;
      });
    }

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Silakan login terlebih dahulu.');
      }

      // MENCARI AKUN YANG SEDANG LOGIN
      final dataAkun = await supabase
          .from('akun')
          .select('id_akun')
          .eq('auth_user_id', user.id)
          .single();

      final idAkun = dataAkun['id_akun'];

      // MENCARI DATA SISWA
      final dataSiswa = await supabase
          .from('siswa')
          .select('id_siswa')
          .eq('id_akun', idAkun)
          .single();

      final idSiswa = dataSiswa['id_siswa'];

      debugPrint('===== RIWAYAT PENGADUAN SISWA =====');
      debugPrint('ID Akun: $idAkun');
      debugPrint('ID Siswa: $idSiswa');

      // MENGAMBIL PENGADUAN MILIK SISWA
      // foto_bukti = foto asli dari Siswa
      // bukti_path = foto bukti penanganan dari Petugas
      final hasil = await supabase
          .from('pengaduan')
          .select('''
            id_pengaduan,
            judul,
            tanggal_pengaduan,
            status_saat_ini,
            lokasi,
            deskripsi,
            foto_bukti,
            bukti_path,
            kategori (
              nama_kategori
            ),
            siswa (
              nama_siswa
            )
          ''')
          .eq('id_siswa', idSiswa)
          .order('created_at', ascending: false);

      debugPrint('Jumlah pengaduan: ${hasil.length}');

      // MENGUMPULKAN ID PENGADUAN
      final List<int> daftarIdPengaduan = hasil
          .map((item) => (item['id_pengaduan'] as num).toInt())
          .toList();

      // MENYIMPAN TANGGAPAN BERDASARKAN ID PENGADUAN
      final Map<int, String> tanggapanPerPengaduan = {};

      // MENGAMBIL TANGGAPAN DARI SUPABASE
      if (daftarIdPengaduan.isNotEmpty) {
        final hasilTanggapan = await supabase
            .from('tanggapan')
            .select('''
              id_pengaduan,
              isi_tanggapan,
              tanggal_tanggapan
            ''')
            .inFilter('id_pengaduan', daftarIdPengaduan)
            .order('tanggal_tanggapan', ascending: false);

        // TANGGAPAN TERBARU UNTUK SETIAP PENGADUAN
        for (final item in hasilTanggapan) {
          final idPengaduan =
              (item['id_pengaduan'] as num).toInt();

          final isiTanggapan =
              item['isi_tanggapan']?.toString() ?? '';

          if (isiTanggapan.trim().isNotEmpty) {
            tanggapanPerPengaduan.putIfAbsent(
              idPengaduan,
              () => isiTanggapan,
            );
          }
        }
      }

      // MEMBUAT DATA UNTUK DITAMPILKAN
      final List<DataPengaduan> dataBaru = [];

      for (final item in hasil) {
        final kategoriData = item['kategori'];
        final siswaData = item['siswa'];

        final String kategori = kategoriData is Map
            ? kategoriData['nama_kategori']?.toString() ?? 'Umum'
            : 'Umum';

        final String namaPengirim = siswaData is Map
            ? siswaData['nama_siswa']?.toString() ?? 'Siswa'
            : 'Siswa';

        final String status =
            item['status_saat_ini']?.toString() ?? 'Menunggu';

        final int idPengaduan =
            (item['id_pengaduan'] as num).toInt();

        // MENGAMBIL TANGGAPAN SESUAI PENGADUAN
        final String tanggapan =
            tanggapanPerPengaduan[idPengaduan] ??
                'Belum ada tanggapan dari petugas.';

        // FOTO ASLI YANG DIKIRIM SISWA
        final String fotoAwal =
            item['foto_bukti']?.toString().trim() ?? '';

        // FOTO BUKTI PENANGANAN DARI PETUGAS
        final String fotoBuktiPetugas =
            item['bukti_path']?.toString().trim() ?? '';

        // LOG UNTUK MEMERIKSA DATA FOTO
        debugPrint('--------------------------------');
        debugPrint('ID Pengaduan: $idPengaduan');
        debugPrint('Judul: ${item['judul']}');
        debugPrint('Foto Siswa: $fotoAwal');
        debugPrint('Foto Bukti Petugas: $fotoBuktiPetugas');
        debugPrint('Status: $status');
        debugPrint('--------------------------------');

        dataBaru.add(
          DataPengaduan(
            judul: item['judul']?.toString() ?? '-',
            kategori: kategori,
            tanggal: formatTanggal(
              item['tanggal_pengaduan']?.toString() ?? '',
            ),
            status: status,
            icon: ikonKategori(kategori),
            deskripsi: item['deskripsi']?.toString() ?? '-',
            pengirim: namaPengirim,
            tanggapan: tanggapan,
            foto: fotoAwal,
            fotoBuktiPetugas: fotoBuktiPetugas,
          ),
        );
      }

      if (!mounted) return;

      setState(() {
        daftarPengaduan = dataBaru;
        sedangMemuat = false;
      });

      debugPrint('===== SELESAI MENGAMBIL PENGADUAN =====');
    } catch (e, stackTrace) {
      debugPrint('Gagal mengambil pengaduan: $e');
      debugPrint('Stack trace: $stackTrace');

      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
        pesanError = e.toString();
      });
    }
  }

  // =======================================================
  // FORMAT TANGGAL
  // =======================================================

  String formatTanggal(String tanggal) {
  if (tanggal.isEmpty) return '-';

  // Ambil bagian tanggal saja, tanpa konversi zona waktu
  final bagianTanggal = tanggal.length >= 10
      ? tanggal.substring(0, 10)
      : tanggal;

  final parsed = DateTime.tryParse(bagianTanggal);

  if (parsed == null) return tanggal;

  const bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  return '${parsed.day} ${bulan[parsed.month - 1]} ${parsed.year}';
}

  // =======================================================
  // IKON BERDASARKAN KATEGORI
  // =======================================================

  IconData ikonKategori(String kategori) {
    final nama = kategori.toLowerCase();

    if (nama.contains('fasilitas')) {
      return Icons.chair_alt;
    } else if (nama.contains('kebersihan')) {
      return Icons.cleaning_services;
    } else if (nama.contains('keamanan')) {
      return Icons.security;
    } else if (nama.contains('bully') ||
        nama.contains('perundungan')) {
      return Icons.report_problem;
    } else if (nama.contains('pembelajaran')) {
      return Icons.school;
    }

    return Icons.report_problem_outlined;
  }

  // =======================================================
  // WARNA STATUS
  // =======================================================

  Color warnaStatus(String status) {
    if (status == 'Selesai') {
      return const Color(0xFF4DDB5B);
    } else if (status == 'Proses') {
      return const Color(0xFFE9B94E);
    }

    return const Color(0xFF8ABDD1);
  }

  // =======================================================
  // FILTER DATA
  // =======================================================

  List<DataPengaduan> get daftarFilter {
    if (filterAktif == 'Semua') {
      return daftarPengaduan;
    }

    return daftarPengaduan
        .where((data) => data.status == filterAktif)
        .toList();
  }

  // =======================================================
  // BUILD
  // =======================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.arrow_back,
                      color: biru,
                    ),
                  ),
                  Text(
                    'Riwayat Pengaduan',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: biru,
                    ),
                  ),
                ],
              ),
            ),

            // FILTER STATUS
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  filterButton('Semua'),
                  filterButton('Menunggu'),
                  filterButton('Proses'),
                  filterButton('Selesai'),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // DAFTAR PENGADUAN
            Expanded(
              child: sedangMemuat
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : pesanError != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  size: 50,
                                  color: Colors.red,
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Gagal memuat pengaduan',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  pesanError!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: ambilPengaduan,
                                  child: const Text('Coba Lagi'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : daftarFilter.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.inbox_outlined,
                                    size: 65,
                                    color: AppColors.biruMuda,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Belum ada pengaduan',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.biruTua,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  const Text(
                                    'Pengaduan dengan status ini belum tersedia.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: ambilPengaduan,
                              child: ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                itemCount: daftarFilter.length,
                                itemBuilder: (context, index) {
                                  final data = daftarFilter[index];
                                  return kartuPengaduan(data);
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: BottomNav(
        selectedIndex: selectedIndex,
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfilSiswa(),
              ),
            );
          }
        },
      ),
    );
  }

  // =======================================================
  // TOMBOL FILTER
  // =======================================================

  Widget filterButton(String nama) {
    final bool aktif = filterAktif == nama;

    return GestureDetector(
      onTap: () {
        setState(() {
          filterAktif = nama;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 7),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: aktif ? AppColors.biruMuda : Colors.white,
          border: Border.all(
            color: aktif
                ? AppColors.biruMuda
                : const Color(0xFFD4DEDF),
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          nama,
          style: TextStyle(
            fontSize: 11,
            color: aktif ? Colors.white : Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // =======================================================
  // KARTU PENGADUAN
  // =======================================================

  Widget kartuPengaduan(DataPengaduan data) {
    return GestureDetector(
      onTap: () {
        debugPrint('===== MEMBUKA DETAIL PENGADUAN =====');
        debugPrint('Judul: ${data.judul}');
        debugPrint('Foto Siswa: ${data.foto}');
        debugPrint('Foto Petugas: ${data.fotoBuktiPetugas}');

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailPengaduan(
              data: data,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F8F8),
          border: Border.all(
            color: const Color(0xFFD1DCDC),
          ),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          children: [
            // IKON KATEGORI
            CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFB2D3E1),
              child: Icon(
                data.icon,
                color: AppColors.biruTua,
                size: 22,
              ),
            ),

            const SizedBox(width: 9),

            // INFORMASI PENGADUAN
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.judul,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: biru,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    data.kategori,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    data.tanggal,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            // STATUS PENGADUAN
            Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: warnaStatus(data.status),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    data.status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF35699F),
                  size: 17,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
