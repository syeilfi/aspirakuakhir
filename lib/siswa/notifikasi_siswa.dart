
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dashboard_siswa.dart';
import 'riwayat_pengaduan.dart';
import 'profil_siswa.dart';
import 'detail_pengaduan.dart';
import 'widgets/bottom_nav_siswa.dart';

class NotifikasiSiswa extends StatefulWidget {
  const NotifikasiSiswa({super.key});

  @override
  State<NotifikasiSiswa> createState() => _NotifikasiSiswaState();
}

class _NotifikasiSiswaState extends State<NotifikasiSiswa> {
  static const Color biru = Color(0xFF243A9B);
  static const Color biruMuda = Color(0xFF65A9C3);
  static const Color cardBg = Color(0xFFF1F6F6);
  static const Color cardBorder = Color(0xFFD5E0E0);

  final supabase = Supabase.instance.client;

  bool sedangMemuat = true;
  String? pesanError;

  List<Map<String, dynamic>> daftarNotifikasi = [];

  @override
  void initState() {
    super.initState();
    ambilNotifikasi();
  }

  // =======================================================
  // MENGAMBIL NOTIFIKASI DARI SUPABASE
  // =======================================================

  Future<void> ambilNotifikasi() async {
    if (!mounted) return;

    setState(() {
      sedangMemuat = true;
      pesanError = null;
    });

    try {
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Kamu belum login.');
      }

      // 1. AMBIL AKUN SISWA
      final dataAkun = await supabase
          .from('akun')
          .select('id_akun')
          .eq('auth_user_id', user.id)
          .single();

      final idAkun = dataAkun['id_akun'];

      // 2. AMBIL DATA SISWA
      final dataSiswa = await supabase
          .from('siswa')
          .select('id_siswa')
          .eq('id_akun', idAkun)
          .single();

      final idSiswa = dataSiswa['id_siswa'];

      // 3. AMBIL PENGADUAN MILIK SISWA
      final dataPengaduan = await supabase
          .from('pengaduan')
          .select('''
            id_pengaduan,
            judul,
            lokasi,
            deskripsi,
            foto_bukti,
            tanggal_pengaduan,
            status_saat_ini,
            kategori(nama_kategori)
          ''')
          .eq('id_siswa', idSiswa);

      if (dataPengaduan.isEmpty) {
        if (!mounted) return;

        setState(() {
          daftarNotifikasi = [];
          sedangMemuat = false;
        });

        return;
      }

      // 4. SIMPAN DETAIL PENGADUAN BERDASARKAN ID
      final Map<String, Map<String, dynamic>> petaPengaduan = {};

      for (final item in dataPengaduan) {
        petaPengaduan[item['id_pengaduan'].toString()] =
            Map<String, dynamic>.from(item);
      }

      final daftarId = dataPengaduan
          .map((item) => item['id_pengaduan'])
          .toList();

      // 5. AMBIL RIWAYAT STATUS
      final dataRiwayat = await supabase
          .from('riwayat_pengaduan')
          .select(
            'id_pengaduan, status, tanggal_pengaduan, catatan',
          )
          .inFilter('id_pengaduan', daftarId)
          .order(
            'tanggal_pengaduan',
            ascending: false,
          );

      final List<Map<String, dynamic>> hasil = [];

      // 6. BUAT NOTIFIKASI PERUBAHAN STATUS
      for (final riwayat in dataRiwayat) {
        final idPengaduan =
            riwayat['id_pengaduan'].toString();

        final pengaduan = petaPengaduan[idPengaduan];

        if (pengaduan == null) continue;

        final status =
            (riwayat['status'] ?? '').toString().trim();

        final statusLower = status.toLowerCase();

        final catatan =
            (riwayat['catatan'] ?? '').toString();

        // LEWATI STATUS AWAL MENUNGGU
        if (statusLower == 'menunggu') {
          continue;
        }

        String judulNotifikasi;
        String deskripsiNotifikasi;
        Color warna;

        if (statusLower == 'proses' ||
            statusLower == 'diproses') {
          judulNotifikasi = 'Pengaduan Sedang Diproses';

          deskripsiNotifikasi =
              'Pengaduan "${pengaduan['judul']}" sedang ditangani oleh petugas.';

          warna = const Color(0xFFE5B84B);
        } else if (statusLower == 'selesai') {
          judulNotifikasi = 'Pengaduan Selesai';

          deskripsiNotifikasi =
              'Pengaduan "${pengaduan['judul']}" sudah selesai ditangani.';

          warna = const Color(0xFF4DDB5B);
        } else {
          judulNotifikasi = 'Status Berubah';

          deskripsiNotifikasi =
              'Status pengaduan "${pengaduan['judul']}" berubah menjadi $status.';

          warna = biruMuda;
        }

        hasil.add({
          'judul': judulNotifikasi,
          'deskripsi': deskripsiNotifikasi,

          // WAKTU NOTIFIKASI DARI RIWAYAT STATUS
          'waktu': formatTanggal(
            riwayat['tanggal_pengaduan'],
          ),

          'warna': warna,

          // KIRIM WAKTU RIWAYAT KE DETAIL PENGADUAN
          'data': buatDataPengaduan(
            pengaduan,
            status,
            catatan,
            riwayat['tanggal_pengaduan'],
          ),
        });
      }

      if (!mounted) return;

      setState(() {
        daftarNotifikasi = hasil;
        sedangMemuat = false;
      });

      debugPrint(
        'Jumlah notifikasi perubahan status: ${hasil.length}',
      );
    } catch (e) {
      debugPrint('Gagal mengambil notifikasi: $e');

      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
        pesanError = e.toString();
      });
    }
  }

  // =======================================================
  // MEMBUAT DATA UNTUK HALAMAN DETAIL
  // =======================================================

  DataPengaduan buatDataPengaduan(
    Map<String, dynamic> pengaduan,
    String status,
    String catatan,
    dynamic tanggalRiwayat,
  ) {
    final kategoriData = pengaduan['kategori'];

    final kategori = kategoriData is Map
        ? (kategoriData['nama_kategori'] ?? 'Umum').toString()
        : 'Umum';

    return DataPengaduan(
      judul: (pengaduan['judul'] ?? '').toString(),
      kategori: kategori,

      // WAKTU DETAIL MENGIKUTI WAKTU NOTIFIKASI
      tanggal: formatTanggal(tanggalRiwayat),

      status: status,
      icon: ambilIcon(kategori),
      deskripsi: (pengaduan['deskripsi'] ?? '').toString(),
      pengirim: 'Saya',
      tanggapan: catatan.isNotEmpty
          ? catatan
          : 'Belum ada tanggapan dari petugas.',
      foto: (pengaduan['foto_bukti'] ?? '').toString(),
    );
  }

  // =======================================================
  // ICON BERDASARKAN KATEGORI
  // =======================================================

  IconData ambilIcon(String kategori) {
    final nama = kategori.toLowerCase();

    if (nama.contains('fasilitas')) {
      return Icons.chair_alt;
    } else if (nama.contains('kebersihan')) {
      return Icons.cleaning_services;
    } else if (nama.contains('bully')) {
      return Icons.people;
    } else if (nama.contains('keamanan')) {
      return Icons.security;
    }

    return Icons.report_problem;
  }

  // =======================================================
  // FORMAT TANGGAL DAN JAM
  // =======================================================

  String formatTanggal(dynamic tanggal) {
    if (tanggal == null) return '-';

    try {
      final date =
          DateTime.parse(tanggal.toString()).toLocal();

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
        'Des'
      ];

      final tanggalTeks =
          '${date.day} ${bulan[date.month - 1]} ${date.year}';

      if (tanggal.toString().contains('T')) {
        final jam =
            date.hour.toString().padLeft(2, '0');

        final menit =
            date.minute.toString().padLeft(2, '0');

        return '$tanggalTeks, $jam:$menit';
      }

      return tanggalTeks;
    } catch (_) {
      return tanggal.toString();
    }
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
            // TOMBOL KEMBALI
            Padding(
              padding: const EdgeInsets.only(
                left: 15,
                top: 12,
              ),
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Icon(
                  Icons.arrow_back,
                  color: biru,
                  size: 25,
                ),
              ),
            ),

            // JUDUL
            const Padding(
              padding: EdgeInsets.only(
                left: 25,
                top: 12,
                bottom: 30,
              ),
              child: Text(
                'Notifikasi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: biru,
                ),
              ),
            ),

            // ISI NOTIFIKASI
            Expanded(
              child: RefreshIndicator(
                onRefresh: ambilNotifikasi,
                color: biru,
                child: Builder(
                  builder: (context) {
                    if (sedangMemuat) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: biru,
                        ),
                      );
                    }

                    if (pesanError != null) {
                      return ListView(
                        physics:
                            const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 100),
                          const Icon(
                            Icons.error_outline,
                            size: 45,
                            color: Colors.redAccent,
                          ),
                          const SizedBox(height: 10),
                          const Center(
                            child: Text(
                              'Gagal memuat notifikasi.',
                              style: TextStyle(
                                color: biru,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                            ),
                            child: Text(
                              pesanError!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.redAccent,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: TextButton(
                              onPressed: ambilNotifikasi,
                              child: const Text('Coba Lagi'),
                            ),
                          ),
                        ],
                      );
                    }

                    if (daftarNotifikasi.isEmpty) {
                      return ListView(
                        physics:
                            const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 100),
                          Icon(
                            Icons.notifications_none,
                            size: 55,
                            color: biruMuda,
                          ),
                          SizedBox(height: 12),
                          Center(
                            child: Text(
                              'Belum ada notifikasi.',
                              style: TextStyle(
                                color: biru,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    return ListView.builder(
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                      ),
                      itemCount: daftarNotifikasi.length,
                      itemBuilder: (context, index) {
                        final item = daftarNotifikasi[index];

                        return kartuNotifikasi(
                          judul: item['judul'].toString(),
                          deskripsi: item['deskripsi'].toString(),
                          waktu: item['waktu'].toString(),
                          warna: item['warna'] as Color,
                          data: item['data'] as DataPengaduan,
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),

      // BOTTOM NAVIGATION SISWA
      bottomNavigationBar: BottomNav(
        selectedIndex: 0,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const DashboardSiswa(),
              ),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const RiwayatPengaduan(),
              ),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfilSiswa(),
              ),
            );
          }
        },
      ),
    );
  }

  // =======================================================
  // KARTU NOTIFIKASI
  // =======================================================

  Widget kartuNotifikasi({
    required String judul,
    required String deskripsi,
    required String waktu,
    required Color warna,
    required DataPengaduan data,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailPengaduan(data: data),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(
          horizontal: 9,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: cardBorder,
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // IKON NOTIFIKASI
            Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: Color(0xFFDCEAF0),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bookmark_border,
                color: biru,
                size: 19,
              ),
            ),

            const SizedBox(width: 8),

            // ISI NOTIFIKASI
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: biru,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    deskripsi,
                    style: const TextStyle(
                      fontSize: 8,
                      color: Colors.black87,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    waktu,
                    style: const TextStyle(
                      fontSize: 7,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 5),

            // PENANDA NOTIFIKASI
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: warna,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
