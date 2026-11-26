import 'package:flutter/material.dart';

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

  // ====== WARNA (diambil dari desain) ======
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

  List<BoxShadow> get _shadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.25),
          blurRadius: 4,
          offset: const Offset(0, 3),
        ),
      ];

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
              Padding(
                padding: const EdgeInsets.only(left: 5),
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

  /// [filter]: 0 = Ditugaskan, 1 = Proses, 2 = Selesai
  void _openDaftarTugas({int filter = 0}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: '/petugas/daftar-tugas'),
        builder: (_) => DaftarTugas(filterAwal: filter),
      ),
    );
  }

  void _openProfil() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfilGuru()),
    );
  }

  void _openNotifikasi() {
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: '/petugas/notifikasi'),
        builder: (_) => const PetugasNotifikasiPage(),
      ),
    );
  }

  // ================= HEADER =================
  Widget _buildHeader() {
    return Row(
      children: [
        const SizedBox(width: 2),
        // Avatar: lingkaran outline + orang
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: navy, width: 2.5),
          ),
          child: ClipOval(
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Positioned(
                  top: 5,
                  child: Icon(Icons.person, size: 24, color: navy),
                ),
                const Positioned(
                  bottom: -6,
                  child: Icon(Icons.person, size: 24, color: navy),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hallo, Guru',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: navy,
                  height: 1.2,
                ),
              ),
              Text(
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
          child: const Icon(Icons.notifications_active,
              size: 30, color: blueIcon),
        ),
        const SizedBox(width: 4),
      ],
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
          Text(
            'Semangat hari ini!',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: navy,
            ),
          ),
          const SizedBox(height: 16),
          Text(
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
            // Menunggu -> Daftar Tugas, filter Ditugaskan
            _statusCard(
              w: cardW,
              h: cardH,
              bg: cardBlue,
              iconBg: waitIcon,
              glyphColor: cardBlue,
              icon: Icons.access_time_filled,
              label: 'Menunggu',
              labelColor: waitText,
              count: '12',
              labelSize: 16,
              onTap: () => _openDaftarTugas(filter: 0),
            ),
            // Proses -> Daftar Tugas, filter Proses
            _statusCard(
              w: cardW,
              h: cardH,
              bg: procBg,
              iconBg: procIcon,
              glyphColor: procBg,
              icon: Icons.access_time_filled,
              label: 'Proses',
              labelColor: procText,
              count: '5',
              labelSize: 16,
              onTap: () => _openDaftarTugas(filter: 1),
            ),
            // Selesai -> Daftar Tugas, filter Selesai
            _statusCard(
              w: cardW,
              h: cardH,
              bg: doneBg,
              iconBg: doneIcon,
              glyphColor: doneBg,
              icon: Icons.person,
              label: 'Selesai',
              labelColor: doneText,
              count: '6',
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
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, size: 20, color: glyphColor),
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
          child: Center(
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
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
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

  Widget _navItem(int index, IconData icon, double size, Color color) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (index == 1) {
          _openDaftarTugas(); // tab tugas
        } else if (index == 2) {
          _openNotifikasi(); // tab notifikasi
        } else if (index == 3) {
          _openProfil(); // tab profil
        } else {
          setState(() => _currentIndex = index);
        }
      },
      child: SizedBox(
        width: 60,
        height: 60,
        child: Icon(icon, size: size, color: color),
      ),
    );
  }
}