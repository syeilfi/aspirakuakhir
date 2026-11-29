
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'daftar_pengaduan.dart';
import 'detail_penugasan_admin.dart';
import 'profil_admin.dart';
import 'dashboard_admin.dart';
import 'widgets/bottom_nav_admin.dart';

class NotifikasiAdmin extends StatefulWidget {
  const NotifikasiAdmin({super.key});

  @override
  State<NotifikasiAdmin> createState() => _NotifikasiAdminState();
}

class _NotifikasiAdminState extends State<NotifikasiAdmin> {
  final Color biru = const Color(0xFF243592);
  final supabase = Supabase.instance.client;

  bool sedangMemuat = true;
  String? pesanError;

  List<Map<String, dynamic>> daftarNotifikasi = [];

  @override
  void initState() {
    super.initState();
    ambilNotifikasi();
  }

  // MENGAMBIL DATA RELASI
  Map<String, dynamic>? ambilRelasi(dynamic relasi) {
    if (relasi is Map) {
      return Map<String, dynamic>.from(relasi);
    }

    if (relasi is List &&
        relasi.isNotEmpty &&
        relasi.first is Map) {
      return Map<String, dynamic>.from(relasi.first);
    }

    return null;
  }

  // FORMAT TANGGAL
  String formatTanggal(dynamic nilai) {
    if (nilai == null) return '-';

    final tanggal = DateTime.tryParse(nilai.toString());

    if (tanggal == null) return nilai.toString();

    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  // FORMAT WAKTU
  String formatWaktu(dynamic nilai) {
    if (nilai == null) return '-';

    final tanggal = DateTime.tryParse(nilai.toString());

    if (tanggal == null) return '-';

    final waktu = tanggal.toLocal();

    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');

    return '$jam.$menit WIB';
  }

  // ICON BERDASARKAN KATEGORI
  IconData iconKategori(String kategori) {
    final nama = kategori.toLowerCase();

    if (nama.contains('fasilitas')) {
      return Icons.chair;
    } else if (nama.contains('kurikulum')) {
      return Icons.calendar_month;
    } else if (nama.contains('kebersihan')) {
      return Icons.cleaning_services;
    } else if (nama.contains('kesiswaan')) {
      return Icons.person;
    } else if (nama.contains('keamanan')) {
      return Icons.security;
    }

    return Icons.assignment;
  }

  // MEMBUAT URL FOTO SUPABASE STORAGE
  Future<String?> buatUrlFoto(dynamic nilaiFoto) async {
    if (nilaiFoto == null) return null;

    String pathFoto = nilaiFoto.toString().trim();

    if (pathFoto.isEmpty) return null;

    if (pathFoto.startsWith('http://') ||
        pathFoto.startsWith('https://')) {
      return pathFoto;
    }

    pathFoto = pathFoto.replaceFirst(
      RegExp(r'^/?bukti-pengaduan/'),
      '',
    );

    try {
      final url = await supabase.storage
          .from('bukti-pengaduan')
          .createSignedUrl(pathFoto, 3600);

      return url;
    } catch (e) {
      debugPrint('Gagal membuat URL foto: $e');
      return null;
    }
  }

  // MENGAMBIL NOTIFIKASI PENGADUAN BARU
  Future<void> ambilNotifikasi() async {
    if (!mounted) return;

    setState(() {
      sedangMemuat = true;
      pesanError = null;
    });

    try {
      // 1. AMBIL DATA PENGADUAN
      final responsePengaduan = await supabase
          .from('pengaduan')
          .select('''
            id_pengaduan,
            id_siswa,
            id_kategori,
            judul,
            tanggal_pengaduan,
            status_saat_ini,
            lokasi,
            deskripsi,
            foto_bukti,
            kategori (
              nama_kategori
            ),
            siswa (
              nama_siswa
            )
          ''')
          .order(
            'tanggal_pengaduan',
            ascending: false,
          );

      // 2. AMBIL PENGADUAN YANG SUDAH DITUGASKAN
      final responsePenugasan = await supabase
          .from('penugasan')
          .select('id_pengaduan');

      final Set<String> idSudahDitugaskan =
          responsePenugasan
              .map((item) => item['id_pengaduan'].toString())
              .toSet();

      // 3. SIAPKAN NOTIFIKASI BARU
      final List<Map<String, dynamic>> hasil = [];

      for (final item in responsePengaduan) {
        final id = item['id_pengaduan'].toString();

        // Lewati pengaduan yang sudah ditugaskan.
        if (idSudahDitugaskan.contains(id)) {
          continue;
        }

        // Hanya pengaduan Menunggu yang belum ditugaskan.
        final status = (item['status_saat_ini'] ?? '')
            .toString()
            .trim()
            .toLowerCase();

        if (status != 'menunggu') {
          continue;
        }

        final kategoriMap = ambilRelasi(item['kategori']);
        final siswaMap = ambilRelasi(item['siswa']);

        final namaKategori =
            kategoriMap?['nama_kategori']?.toString() ?? 'Lainnya';

        final namaSiswa =
            siswaMap?['nama_siswa']?.toString() ?? '-';

        final fotoUrl = await buatUrlFoto(item['foto_bukti']);

       hasil.add({
  'id_pengaduan': item['id_pengaduan'],
  'id_siswa': item['id_siswa'],
  'id_kategori': item['id_kategori'],
  'judul': item['judul']?.toString() ??
      'Pengaduan tanpa judul',
  'deskripsi': item['deskripsi']?.toString() ?? '-',
  'lokasi': item['lokasi']?.toString() ?? '-',
  'kategori': namaKategori,
  'nama_siswa': namaSiswa,
  'icon': iconKategori(namaKategori),

  // DATA FOTO
  'foto_bukti': item['foto_bukti'],
  'foto': item['foto_bukti'],
  'foto_url': fotoUrl,

  'jenis': 'Baru',
  'baru': true,
  'sudah_ditugaskan': false,
  'status': 'Menunggu',
  'tanggal': formatTanggal(item['tanggal_pengaduan']),
  'waktu': formatWaktu(item['tanggal_pengaduan']),
  'pesan_status':
      'Ada pengaduan baru yang menunggu untuk ditugaskan.',
});
      }

      if (!mounted) return;

      setState(() {
        daftarNotifikasi = hasil;
        sedangMemuat = false;
      });

      debugPrint('Jumlah pengaduan baru: ${hasil.length}');
    } catch (e) {
      debugPrint('Gagal mengambil notifikasi: $e');

      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
        pesanError = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 38, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // JUDUL
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Notifikasi',
                      style: TextStyle(
                        color: biru,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: ambilNotifikasi,
                    tooltip: 'Muat ulang',
                    icon: Icon(
                      Icons.refresh,
                      color: biru,
                      size: 21,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // DAFTAR NOTIFIKASI
              Expanded(
                child: sedangMemuat
                    ? Center(
                        child: CircularProgressIndicator(
                          color: biru,
                        ),
                      )
                    : pesanError != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    color: Colors.red,
                                    size: 35,
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Notifikasi gagal dimuat',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    pesanError!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 9,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton(
                                    onPressed: ambilNotifikasi,
                                    child: const Text('Coba Lagi'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : daftarNotifikasi.isEmpty
                            ? const Center(
                                child: Text(
                                  'Tidak ada pengaduan baru',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: daftarNotifikasi.length,
                                itemBuilder: (context, index) {
                                  return kartuNotifikasi(
                                    daftarNotifikasi[index],
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: BottomNavAdmin(
        selectedIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const DashboardAdmin(),
              ),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const DaftarPengaduan(),
              ),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfilAdmin(),
              ),
            );
          }
        },
      ),
    );
  }

  // KARTU NOTIFIKASI
  Widget kartuNotifikasi(Map<String, dynamic> data) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailPenugasanAdmin(
              data: data,
            ),
          ),
        ).then((_) {
          ambilNotifikasi();
        });
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(
          horizontal: 9,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F8F8),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFFD5DEDE),
            width: 0.8,
          ),
        ),
        child: Row(
          children: [
            // IKON
            Container(
              width: 29,
              height: 29,
              decoration: BoxDecoration(
                color: const Color(0xFFE0EDF3),
                border: Border.all(
                  color: const Color(0xFFB8D0DD),
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                data['icon'] as IconData,
                color: const Color(0xFF386A9C),
                size: 19,
              ),
            ),

            const SizedBox(width: 9),

            // INFORMASI NOTIFIKASI
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pengaduan Baru',
                    style: TextStyle(
                      color: Color(0xFF294B82),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    data['judul']?.toString() ?? '-',
                    style: const TextStyle(
                      color: Color(0xFF505050),
                      fontSize: 9,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 3),

                  Text(
                    data['pesan_status']?.toString() ?? '',
                    style: const TextStyle(
                      color: Color(0xFF666666),
                      fontSize: 8,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 3),

                  Text(
                    '${data['tanggal']} • ${data['waktu']}',
                    style: const TextStyle(
                      color: Color(0xFF666666),
                      fontSize: 8,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 5),

            // LINGKARAN KUNING PENANDA NOTIFIKASI BARU
            const CircleAvatar(
              radius: 3.5,
              backgroundColor: Color(0xFFE5B93E),
            ),
          ],
        ),
      ),
    );
  }
}
