
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'daftar_tugas.dart';
import 'notifikasi_guru.dart';
import 'profil_guru.dart';

/// Halaman Dashboard Petugas (Guru)
class DashboardGuru extends StatefulWidget {
  const DashboardGuru({super.key});

  @override
  State<DashboardGuru> createState() => _PetugasDashboardPageState();
}

class _PetugasDashboardPageState extends State<DashboardGuru> {
  int _currentIndex = 0;

  // ====== WARNA ======
  static const Color navy = Color(0xFF243A9B);
  static const Color navyButton = Color(0xFF223592);
  static const Color teal = Color(0xFF5B9DB8);
  static const Color cardBlue = Color(0xFFB0CFDF);
  static const Color blueText = Color(0xFF3A6EA5);
  static const Color blueIcon = Color(0xFF2F63A0);
  static const Color navInactive = Color(0xFF5FA3C7);

  static const Color waitIcon = Color(0xFF3368A0);
  static const Color waitText = Color(0xFF3368A0);

  static const Color procBg = Color(0xFFEBC882);
  static const Color procIcon = Color(0xFFD79300);
  static const Color procText = Color(0xFFD79300);

  static const Color doneBg = Color(0xFF7CEB7C);
  static const Color doneIcon = Color(0xFF00D707);
  static const Color doneText = Color(0xFF00D707);

  final supabase = Supabase.instance.client;

  // ====== DATA GURU ======
  String namaGuru = 'Guru';
  String? fotoProfilUrl;

  int jumlahMenunggu = 0;
  int jumlahProses = 0;
  int jumlahSelesai = 0;

  bool sedangMemuat = true;

  List<BoxShadow> get _shadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.25),
          blurRadius: 4,
          offset: const Offset(0, 3),
        ),
      ];

  @override
  void initState() {
    super.initState();
    _muatDashboard();
  }

  // =======================================================
  // MENGAMBIL DATA DASHBOARD SESUAI AKUN GURU YANG LOGIN
  // =======================================================

  Future<void> _muatDashboard() async {
    if (!mounted) return;

    // CEK LOGIN SEBELUM MEMUAT DATA
    final user = supabase.auth.currentUser;

    debugPrint('========== CEK DASHBOARD GURU ==========');
    debugPrint('1. USER LOGIN: ${user?.id}');

    // Jika pengguna sudah logout, jangan menjalankan query.
    // Ini mencegah error USER LOGIN NULL dan SnackBar gagal.
    if (user == null) {
      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
        namaGuru = 'Guru';
        fotoProfilUrl = null;
        jumlahMenunggu = 0;
        jumlahProses = 0;
        jumlahSelesai = 0;
      });

      debugPrint('Dashboard dilewati karena pengguna sudah logout.');
      debugPrint('========================================');
      return;
    }

    setState(() {
      sedangMemuat = true;
    });

    try {
      // ===================================================
      // MENGAMBIL DATA AKUN
      // ===================================================

      final akun = await supabase
          .from('akun')
          .select('id_akun, username, auth_user_id')
          .eq('auth_user_id', user.id)
          .maybeSingle();

      debugPrint('2. DATA AKUN: $akun');

      if (akun == null) {
        throw Exception('Data akun tidak ditemukan.');
      }

      // ===================================================
      // MENGAMBIL DATA PETUGAS TERMASUK FOTO PROFIL
      // ===================================================

      final petugas = await supabase
          .from('petugas')
          .select('id_petugas, nama_petugas, id_akun, foto_profil')
          .eq('id_akun', akun['id_akun'])
          .maybeSingle();

      debugPrint('3. DATA PETUGAS: $petugas');

      if (petugas == null) {
        throw Exception('Data petugas tidak ditemukan.');
      }

      final idPetugas = petugas['id_petugas'];

      final nama = petugas['nama_petugas']?.toString() ?? 'Guru';

      // ===================================================
      // MENGAMBIL FOTO PROFIL DARI STORAGE
      // ===================================================

      String? urlFoto;

      final pathFoto = petugas['foto_profil']?.toString();

      if (pathFoto != null && pathFoto.isNotEmpty) {
        try {
          urlFoto = await supabase.storage
              .from('foto-profil')
              .createSignedUrl(pathFoto, 3600);

          debugPrint('4. URL FOTO GURU: $urlFoto');
        } catch (e) {
          debugPrint('Gagal mengambil foto profil Guru: $e');
          urlFoto = null;
        }
      }

      // ===================================================
      // MENGAMBIL PENUGASAN MILIK GURU YANG LOGIN
      // ===================================================

      final dataTugas = await supabase
          .from('penugasan')
          .select('''
            id_penugasan,
            id_pengaduan,
            id_petugas,
            status_penugasan,
            pengaduan (
              status_saat_ini
            )
          ''')
          .eq('id_petugas', idPetugas);

      debugPrint('5. JUMLAH TUGAS: ${dataTugas.length}');
      debugPrint('6. DATA TUGAS: $dataTugas');

      // ===================================================
      // MENGHITUNG STATUS PENUGASAN
      // ===================================================

      int menunggu = 0;
      int proses = 0;
      int selesai = 0;

      for (final tugas in dataTugas) {
        final statusPenugasan = tugas['status_penugasan']
                ?.toString()
                .trim()
                .toLowerCase() ??
            '';

        if (statusPenugasan == 'ditugaskan') {
          // Tugas baru hanya muncul pada notifikasi.
          continue;
        } else if (statusPenugasan == 'menunggu') {
          menunggu++;
        } else if (statusPenugasan == 'proses' ||
            statusPenugasan == 'diproses') {
          proses++;
        } else if (statusPenugasan == 'selesai') {
          selesai++;
        }
      }

      // ===================================================
      // MENAMPILKAN HASIL
      // ===================================================

      if (!mounted) return;

      setState(() {
        namaGuru = nama;
        fotoProfilUrl = urlFoto;

        jumlahMenunggu = menunggu;
        jumlahProses = proses;
        jumlahSelesai = selesai;

        sedangMemuat = false;
      });

      debugPrint('7. HASIL AKHIR:');
      debugPrint('Menunggu: $menunggu');
      debugPrint('Proses: $proses');
      debugPrint('Selesai: $selesai');
      debugPrint('Foto profil: $fotoProfilUrl');
      debugPrint('========================================');
    } catch (e, stackTrace) {
      debugPrint('ERROR DASHBOARD: $e');
      debugPrint('$stackTrace');

      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
      });

      // Jika ternyata pengguna logout ketika query berjalan,
      // jangan tampilkan notifikasi gagal memuat data.
      if (supabase.auth.currentUser == null) {
        debugPrint('Query dihentikan karena sesi login sudah berakhir.');
        return;
      }

      // Notifikasi hanya muncul jika memang terjadi kegagalan
      // ketika sesi pengguna masih aktif.
      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat data dashboard: $e'),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  // =======================================================
  // NAVIGASI
  // =======================================================

  /// filter: 0 = Menunggu, 1 = Proses, 2 = Selesai
  void _openDaftarTugas({int filter = 0}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(
          name: '/petugas/daftar-tugas',
        ),
        builder: (_) => DaftarTugas(filterAwal: filter),
      ),
    ).then((_) {
      if (!mounted) return;
      _muatDashboard();
    });
  }

  void _openProfil() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ProfilGuru(),
      ),
    ).then((_) {
      if (!mounted) return;
      _muatDashboard();
    });
  }

  void _openNotifikasi() {
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(
          name: '/petugas/notifikasi',
        ),
        builder: (_) => const PetugasNotifikasiPage(),
      ),
    ).then((_) {
      if (!mounted) return;
      _muatDashboard();
    });
  }

  // ================= HEADER =================

  Widget _buildHeader() {
    return Row(
      children: [
        const SizedBox(width: 2),

        // FOTO PROFIL GURU
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: navy,
              width: 2.5,
            ),
            color: const Color(0xFFE8EDF5),
          ),
          child: ClipOval(
            child: fotoProfilUrl != null
                ? Image.network(
                    fotoProfilUrl!,
                    width: 38,
                    height: 38,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildFotoDefault();
                    },
                  )
                : _buildFotoDefault(),
          ),
        ),

        const SizedBox(width: 18),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hallo, $namaGuru',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: navy,
                  height: 1.2,
                ),
              ),
              const Text(
                'SMK Negeri 8 Malang',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: teal,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),

        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _openNotifikasi,
          child: const Icon(
            Icons.notifications_active,
            size: 30,
            color: blueIcon,
          ),
        ),

        const SizedBox(width: 4),
      ],
    );
  }

  // FOTO DEFAULT
  Widget _buildFotoDefault() {
    return const Icon(
      Icons.account_circle_outlined,
      size: 28,
      color: navy,
    );
  }

  // ================= BANNER =================

  Widget _buildBanner() {
    return Container(
      width: double.infinity,
      height: 110,
      padding: const EdgeInsets.fromLTRB(17, 20, 17, 0),
      decoration: BoxDecoration(
        color: cardBlue,
        borderRadius: BorderRadius.circular(10),
        boxShadow: _shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Semangat hari ini!',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: navy,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Setiap langkah kecil\nmembantu perubahan kecil',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: blueText,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }

  // ================= STATUS =================

  Widget _buildStatusRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardW = constraints.maxWidth * 0.29;
        final cardH = cardW * 1.1;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // MENUNGGU
            _statusCard(
              w: cardW,
              h: cardH,
              bg: cardBlue,
              iconBg: waitIcon,
              glyphColor: cardBlue,
              icon: Icons.assignment_turned_in,
              label: 'Menunggu',
              labelColor: waitText,
              count: sedangMemuat
                  ? '...'
                  : jumlahMenunggu.toString(),
              labelSize: 14,
              onTap: () => _openDaftarTugas(filter: 0),
            ),

            // PROSES
            _statusCard(
              w: cardW,
              h: cardH,
              bg: procBg,
              iconBg: procIcon,
              glyphColor: procBg,
              icon: Icons.access_time_filled,
              label: 'Proses',
              labelColor: procText,
              count: sedangMemuat
                  ? '...'
                  : jumlahProses.toString(),
              labelSize: 16,
              onTap: () => _openDaftarTugas(filter: 1),
            ),

            // SELESAI
            _statusCard(
              w: cardW,
              h: cardH,
              bg: doneBg,
              iconBg: doneIcon,
              glyphColor: doneBg,
              icon: Icons.person,
              label: 'Selesai',
              labelColor: doneText,
              count: sedangMemuat
                  ? '...'
                  : jumlahSelesai.toString(),
              labelSize: 16,
              onTap: () => _openDaftarTugas(filter: 2),
            ),
          ],
        );
      },
    );
  }

  Widget _statusCard({
    required double w,
    required double h,
    required Color bg,
    required Color iconBg,
    required Color glyphColor,
    required IconData icon,
    required String label,
    required Color labelColor,
    required String count,
    required double labelSize,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          boxShadow: _shadow,
        ),
        child: Column(
          children: [
            const SizedBox(height: 11),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 20,
                color: glyphColor,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: labelSize,
                fontWeight: FontWeight.w700,
                color: labelColor,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              count,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: labelColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= BUTTON =================

  Widget _buildTaskButton() {
    return Container(
      width: double.infinity,
      height: 43,
      decoration: BoxDecoration(
        color: navyButton,
        borderRadius: BorderRadius.circular(8),
        boxShadow: _shadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _openDaftarTugas(),
          child: const Center(
            child: Text(
              'Lihat Daftar Tugas',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= BOTTOM NAV =================

  Widget _buildBottomNav() {
    return Container(
      height: 84,
      decoration: BoxDecoration(
        color: const Color(0xFFFCFAF7),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(14),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 6,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(0, Icons.home_filled, 38, blueIcon),
          _navItem(1, Icons.assignment_turned_in, 32, navInactive),
          _navItem(2, Icons.notifications, 32, navInactive),
          _navItem(3, Icons.account_circle, 32, navInactive),
        ],
      ),
    );
  }

  Widget _navItem(
    int index,
    IconData icon,
    double size,
    Color color,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (index == 1) {
          _openDaftarTugas();
        } else if (index == 2) {
          _openNotifikasi();
        } else if (index == 3) {
          _openProfil();
        } else {
          setState(() => _currentIndex = index);
        }
      },
      child: SizedBox(
        width: 60,
        height: 60,
        child: Icon(
          icon,
          size: size,
          color: color,
        ),
      ),
    );
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 40, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 32),
              _buildBanner(),
              const SizedBox(height: 32),
              const Padding(
                padding: EdgeInsets.only(left: 5),
                child: Text(
                  'Status Laporan',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: navy,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              _buildStatusRow(),
              const SizedBox(height: 43),
              _buildTaskButton(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }
}
