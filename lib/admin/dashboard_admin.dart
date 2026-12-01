
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'daftar_siswa.dart';
import 'daftar_guru.dart';
import 'daftar_pengaduan.dart';
import 'notifikasi_admin.dart';
import 'profil_admin.dart';
import 'widgets/bottom_nav_admin.dart';

class DashboardAdmin extends StatefulWidget {
  const DashboardAdmin({super.key});

  @override
  State<DashboardAdmin> createState() => _DashboardAdminState();
}

class _DashboardAdminState extends State<DashboardAdmin> {
  final Color biru = const Color(0xFF293B95);
  final Color biruMuda = const Color(0xFF65A9C3);

  final supabase = Supabase.instance.client;

  int jumlahMenunggu = 0;
  int jumlahProses = 0;
  int jumlahSelesai = 0;

  int jumlahSiswa = 0;
  int jumlahGuru = 0;

  bool sedangMemuat = true;
  bool sedangMemuatAkun = true;

  // STATISTIK BULANAN
  final int tahunStatistik = 2026;

  final List<String> namaBulan = [
    'Jan', 'Feb', 'Mar', 'Apr',
    'Mei', 'Jun', 'Jul', 'Agu',
    'Sep', 'Okt', 'Nov', 'Des',
  ];

  List<int> jumlahBulanan = List.filled(12, 0);

  // KATEGORI PENGADUAN
  // Tetap menggunakan kategori dari kode asli kamu.
  final List<String> daftarKategori = [
    'Fasilitas',
    'Kesiswaan',
    'Kurikulum',
    'Humas',
  ];

  Map<String, int> jumlahKategori = {
    'Fasilitas': 0,
    'Kesiswaan': 0,
    'Kurikulum': 0,
    'Humas': 0,
  };

  @override
  void initState() {
    super.initState();

    ambilDataDashboard();
    ambilJumlahAkun();
  }

  // ==========================================
  // MENGAMBIL JUMLAH SISWA DAN GURU
  // ==========================================
  Future<void> ambilJumlahAkun() async {
    try {
      final dataSiswa = await supabase
          .from('siswa')
          .select('id_siswa');

      final dataGuru = await supabase
          .from('petugas')
          .select('id_petugas');

      if (!mounted) return;

      setState(() {
        jumlahSiswa = dataSiswa.length;
        jumlahGuru = dataGuru.length;
        sedangMemuatAkun = false;
      });
    } catch (e) {
      debugPrint('Gagal mengambil jumlah siswa/guru: $e');

      if (!mounted) return;

      setState(() {
        sedangMemuatAkun = false;
      });
    }
  }

  // ==========================================
  // MENGAMBIL DATA DASHBOARD DARI SUPABASE
  // ==========================================
  Future<void> ambilDataDashboard() async {
    try {
      // Mengambil semua data pengaduan.
      final data = await supabase
          .from('pengaduan')
          .select(
            'id_pengaduan, status_saat_ini, tanggal_pengaduan, '
            'id_kategori, kategori(nama_kategori)',
          );

      // Mengambil ID pengaduan yang sudah ditugaskan.
      final dataPenugasan = await supabase
          .from('penugasan')
          .select('id_pengaduan');

      // Membuat daftar ID pengaduan yang sudah ditugaskan.
      final idSudahDitugaskan = dataPenugasan
          .map((item) => item['id_pengaduan'].toString())
          .toSet();

      int menunggu = 0;
      int proses = 0;
      int selesai = 0;

      List<int> bulanan = List.filled(12, 0);

      Map<String, int> kategori = {
        'Fasilitas': 0,
        'Kesiswaan': 0,
        'Kurikulum': 0,
        'Humas': 0,
      };

      for (final pengaduan in data) {
        final idPengaduan =
            pengaduan['id_pengaduan'].toString();

        final sudahDitugaskan =
            idSudahDitugaskan.contains(idPengaduan);

        // ======================================
        // STATUS: HANYA PENGADUAN YANG DITUGASKAN
        // ======================================
        if (sudahDitugaskan) {
          final status = (pengaduan['status_saat_ini'] ?? '')
              .toString()
              .trim()
              .toLowerCase();

          if (status == 'menunggu') {
            menunggu++;
          } else if (status == 'proses' ||
              status == 'diproses') {
            proses++;
          } else if (status == 'selesai') {
            selesai++;
          }

          // ====================================
          // STATISTIK BULANAN
          // HANYA PENGADUAN YANG SUDAH DITUGASKAN
          // ====================================
          final tanggal = pengaduan['tanggal_pengaduan'];

          if (tanggal != null) {
            final parsedTanggal =
                DateTime.tryParse(tanggal.toString());

            if (parsedTanggal != null &&
                parsedTanggal.year == tahunStatistik) {
              bulanan[parsedTanggal.month - 1]++;
            }
          }
        }

        // ======================================
        // KATEGORI PENGADUAN
        // Tetap menghitung semua pengaduan
        // sesuai kode dashboard asli kamu.
        // ======================================
        final relasiKategori = pengaduan['kategori'];

        String namaKategori = '';

        if (relasiKategori is Map) {
          namaKategori =
              (relasiKategori['nama_kategori'] ?? '').toString();
        } else if (relasiKategori is List &&
            relasiKategori.isNotEmpty &&
            relasiKategori.first is Map) {
          namaKategori =
              (relasiKategori.first['nama_kategori'] ?? '')
                  .toString();
        }

        final namaNormal = namaKategori.trim().toLowerCase();

        for (final nama in daftarKategori) {
          if (nama.toLowerCase() == namaNormal) {
            kategori[nama] = (kategori[nama] ?? 0) + 1;
            break;
          }
        }
      }

      if (!mounted) return;

      setState(() {
        jumlahMenunggu = menunggu;
        jumlahProses = proses;
        jumlahSelesai = selesai;

        jumlahBulanan = bulanan;
        jumlahKategori = kategori;

        sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
      });

      tampilPesan(
        context,
        'Gagal mengambil data dashboard: $e',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Row(
                children: [
                  Icon(
                    Icons.account_circle,
                    color: biru,
                    size: 35,
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Hallo, Admin',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Color(0xFF293B95),
                        ),
                      ),
                      Text(
                        'SMK Negeri 8 Malang',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF65A9C3),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // RINGKASAN ADUAN
              Row(
                children: [
                  Expanded(
                    child: kartuStatus(
                      'Menunggu',
                      sedangMemuat
                          ? '...'
                          : jumlahMenunggu.toString(),
                      Icons.access_time_filled,
                      const Color(0xFFB5D8E8),
                      const Color(0xFF356B9E),
                      () => bukaDaftarPengaduan(
                        context,
                        status: 'Menunggu',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: kartuStatus(
                      'Proses',
                      sedangMemuat
                          ? '...'
                          : jumlahProses.toString(),
                      Icons.access_time_filled,
                      const Color(0xFFFFD477),
                      const Color(0xFFB98200),
                      () => bukaDaftarPengaduan(
                        context,
                        status: 'Proses',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: kartuStatus(
                      'Selesai',
                      sedangMemuat
                          ? '...'
                          : jumlahSelesai.toString(),
                      Icons.check_circle,
                      const Color(0xFF83E98B),
                      const Color(0xFF00A52A),
                      () => bukaDaftarPengaduan(
                        context,
                        status: 'Selesai',
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // STATISTIKA ADUAN BULANAN
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: biruMuda,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Statistika Aduan Bulanan $tahunStatistik',
                      style: TextStyle(
                        color: biru,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (sedangMemuat)
                      const SizedBox(
                        height: 115,
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else
                      grafikBulanan(),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // KATEGORI PENGADUAN
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0EDF2),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 3,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kategori Pengaduan',
                      style: TextStyle(
                        color: biru,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 5),

                    if (sedangMemuat)
                      const Padding(
                        padding: EdgeInsets.all(15),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else
                      ...kategoriTerurut().map((kategori) {
                        return kategoriItem(
                          iconKategori(kategori.key),
                          kategori.key,
                          kategori.value.toString(),
                          () {
                            bukaDaftarPengaduan(
                              context,
                              kategori: kategori.key,
                            );
                          },
                        );
                      }),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // LIHAT SEMUA ADUAN
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: () {
                    bukaDaftarPengaduan(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF356B9E),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  child: const Text(
                    'Lihat Semua Aduan',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // DATA SISWA DAN GURU
              Row(
                children: [
                  Expanded(
                    child: menuData(
                      Icons.person,
                      'Data\nSiswa',
                      sedangMemuatAkun
                          ? '...'
                          : jumlahSiswa.toString(),
                      () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const DaftarSiswa(),
                          ),
                        );

                        // Memperbarui jumlah setelah kembali.
                        ambilJumlahAkun();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: menuData(
                      Icons.person,
                      'Data\nGuru',
                      sedangMemuatAkun
                          ? '...'
                          : jumlahGuru.toString(),
                      () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const DaftarGuru(),
                          ),
                        );

                        // Memperbarui jumlah setelah kembali.
                        ambilJumlahAkun();
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      // BOTTOM NAVIGATION ADMIN
      bottomNavigationBar: BottomNavAdmin(
        selectedIndex: 0,
        onTap: (index) {
          if (index == 0) {
            // Tetap di Dashboard Admin.
          } else if (index == 1) {
            bukaDaftarPengaduan(context);
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const NotifikasiAdmin(),
              ),
            );
          } else if (index == 3) {
            Navigator.push(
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

  // ==========================================
  // GRAFIK BULANAN
  // ==========================================
  Widget grafikBulanan() {
    final nilaiTertinggi = jumlahBulanan.isEmpty
        ? 0
        : jumlahBulanan.reduce((a, b) => a > b ? a : b);

    final skalaMaksimal = nilaiTertinggi == 0
        ? 10
        : ((nilaiTertinggi + 9) ~/ 10) * 10;

    final nilaiTengah = skalaMaksimal ~/ 2;

    return SizedBox(
      height: 125,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            height: 95,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  skalaMaksimal.toString(),
                  style: const TextStyle(fontSize: 9),
                ),
                Text(
                  nilaiTengah.toString(),
                  style: const TextStyle(fontSize: 9),
                ),
                const Text(
                  '0',
                  style: TextStyle(fontSize: 9),
                ),
              ],
            ),
          ),

          const SizedBox(width: 7),

          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(12, (index) {
                      final jumlah = jumlahBulanan[index];

                      final tinggi = jumlah == 0
                          ? 2.0
                          : (jumlah / skalaMaksimal * 85)
                              .clamp(2.0, 85.0)
                              .toDouble();

                      return Expanded(
                        child: Tooltip(
                          message:
                              '${namaBulan[index]}: $jumlah pengaduan',
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                width: 10,
                                height: tinggi,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF5791B5),
                                  borderRadius:
                                      BorderRadius.circular(3),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 5),

                Row(
                  children: List.generate(12, (index) {
                    return Expanded(
                      child: Text(
                        namaBulan[index],
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 8),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MENGURUTKAN KATEGORI DARI TERBANYAK
  // ==========================================
  List<MapEntry<String, int>> kategoriTerurut() {
    final hasil = jumlahKategori.entries.toList();

    hasil.sort((a, b) => b.value.compareTo(a.value));

    return hasil;
  }

  // ==========================================
  // ICON SESUAI KATEGORI
  // ==========================================
  IconData iconKategori(String nama) {
    switch (nama.toLowerCase()) {
      case 'fasilitas':
        return Icons.apartment;

      case 'kesiswaan':
        return Icons.groups;

      case 'kurikulum':
        return Icons.menu_book;

      case 'humas':
        return Icons.campaign;

      default:
        return Icons.category;
    }
  }

  // ==========================================
  // NAVIGASI KE DAFTAR PENGADUAN
  // ==========================================
  void bukaDaftarPengaduan(
    BuildContext context, {
    String status = 'Semua',
    String? kategori,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DaftarPengaduan(
          filterAwal: status,
          filterKategori: kategori,
        ),
      ),
    );
  }

  // ==========================================
  // KARTU STATUS
  // ==========================================
  Widget kartuStatus(
    String judul,
    String jumlah,
    IconData icon,
    Color warna,
    Color warnaIcon,
    VoidCallback aksi,
  ) {
    return InkWell(
      onTap: aksi,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: warna,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Column(
          children: [
            Icon(icon, color: warnaIcon, size: 22),
            const SizedBox(height: 5),
            Text(
              judul,
              style: TextStyle(
                color: warnaIcon,
                fontSize: 12,
              ),
            ),
            Text(
              jumlah,
              style: TextStyle(
                color: warnaIcon,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // ITEM KATEGORI
  // ==========================================
  Widget kategoriItem(
    IconData icon,
    String nama,
    String jumlah,
    VoidCallback aksi,
  ) {
    return InkWell(
      onTap: aksi,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Color(0xFFCAD8DE),
            ),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: const Color(0xFFB5D8E8),
              child: Icon(
                icon,
                size: 15,
                color: const Color(0xFF293B95),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                nama,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF293B95),
                ),
              ),
            ),
            Text(
              jumlah,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF293B95),
              ),
            ),
            const SizedBox(width: 5),
            const Icon(
              Icons.chevron_right,
              size: 16,
              color: Color(0xFF65A9C3),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // MENU DATA SISWA DAN GURU
  // ==========================================
  Widget menuData(
    IconData icon,
    String judul,
    String jumlah,
    VoidCallback aksi,
  ) {
    return InkWell(
      onTap: aksi,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 130,
        decoration: BoxDecoration(
          color: const Color(0xFFE0EDF2),
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 3,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: const Color(0xFF293B95),
              size: 40,
            ),
            const SizedBox(height: 3),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF293B95),
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              jumlah,
              style: const TextStyle(
                color: Color(0xFF293B95),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // PESAN
  // ==========================================
  void tampilPesan(
    BuildContext context,
    String pesan,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }
}
