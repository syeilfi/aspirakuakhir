
import 'package:flutter/material.dart';

import 'dashboard_admin.dart';
import 'daftar_pengaduan.dart';
import 'notifikasi_admin.dart';
import 'widgets/bottom_nav_admin.dart';
import 'package:aspiraku/screens/siswa/konfirmasi_logout.dart';

/// Halaman Profil (Admin)
class ProfilAdmin extends StatelessWidget {
  const ProfilAdmin({super.key});

  // DATA ADMIN
  static const String nama = 'Admin';
  static const String peran = 'Administrator';
  static const String username = 'Admin';
  static const String email = 'admin@sekolah.ch.id';
  static const String nip = '2345678911098';
  static const String jabatan = 'Administrator';

  // WARNA
  static const Color navy = Color(0xFF243A9B);
  static const Color blue = Color(0xFF3368A0);
  static const Color cardBg = Color(0xFFEEF4F5);
  static const Color cardBorder = Color(0xFF4F7DAF);
  static const Color divider = Color(0xFFD5E0E0);
  static const Color textDark = Color(0xFF333333);
  static const Color iconCircle = Color(0xFF7FB1DB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),

              _buildTopBar(context),

              const SizedBox(height: 32),

              _buildAvatarRow(),

              const SizedBox(height: 33),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: _buildInfoCard(),
              ),

              const SizedBox(height: 35),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 21),
                child: _buildButton(
                  context,
                  label: 'Log Out',
                  icon: Icons.exit_to_app,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const KonfirmasiLogout(),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: BottomNavAdmin(
        selectedIndex: 3,
        onTap: (index) {
          if (index == 0) {
            // DASHBOARD
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const DashboardAdmin(),
              ),
            );
          } else if (index == 1) {
            // DAFTAR PENGADUAN
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const DaftarPengaduan(),
              ),
            );
          } else if (index == 2) {
            // NOTIFIKASI
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const NotifikasiAdmin(),
              ),
            );
          } else if (index == 3) {
            // TETAP DI HALAMAN PROFIL
          }
        },
      ),
    );
  }

  // TOP BAR
  Widget _buildTopBar(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 30,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 30,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.maybePop(context),
              child: const Icon(
                Icons.arrow_back,
                size: 26,
                color: navy,
              ),
            ),
          ),

          const Text(
            'Profil',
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

  // AVATAR DAN NAMA
  Widget _buildAvatarRow() {
    return Padding(
      padding: const EdgeInsets.only(left: 43),
      child: Row(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: const BoxDecoration(
              color: Color(0xFF47494C),
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Stack(
                children: [
                  // KEPALA
                  Positioned(
                    left: 23,
                    top: 16,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        color: Color(0xFFC8C9CB),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),

                  // BADAN
                  Positioned(
                    left: 10,
                    top: 55,
                    child: Container(
                      width: 56,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: Color(0xFFC8C9CB),
                        borderRadius: BorderRadius.vertical(
                          top: Radius.elliptical(28, 21),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 14),

          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nama,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: blue,
                  height: 1.2,
                ),
              ),

              Text(
                peran,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: textDark,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // KARTU INFORMASI
  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      height: 193,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: cardBorder,
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          // GARIS PEMISAH
          _line(47),
          _line(94),
          _line(140),

          // USERNAME
          _text('Username', 31, 18, _label),
          _text(':', 31, 108, _label),
          _text(username, 31, 122, _value),

          // EMAIL
          _text('Email', 78, 18, _label),
          _text(':', 78, 108, _label),
          _text(email, 78, 122, _value),

          // NIP
          _text('NIP', 124, 18, _label),
          _text(':', 123, 108, _label),
          _text(nip, 124, 122, _value),

          // JABATAN
          _text('Jabatan', 167, 18, _label),
          _text(':', 167, 108, _label),
          _text(jabatan, 167, 122, _value),
        ],
      ),
    );
  }

  static const TextStyle _label = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w700,
    color: navy,
    height: 1.2,
  );

  static const TextStyle _value = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w700,
    color: blue,
    height: 1.2,
  );

  Widget _line(double y) {
    return Positioned(
      top: y,
      left: 18,
      right: 16,
      child: Container(
        height: 1,
        color: divider,
      ),
    );
  }

  Widget _text(
    String t,
    double cy,
    double left,
    TextStyle style,
  ) {
    return Positioned(
      top: cy - 7.5,
      left: left,
      child: Text(
        t,
        style: style,
      ),
    );
  }

  // TOMBOL LOG OUT
  Widget _buildButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      height: 41,
      decoration: BoxDecoration(
        color: blue,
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
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.only(left: 85),
            child: Row(
              children: [
                Container(
                  width: 23,
                  height: 23,
                  decoration: const BoxDecoration(
                    color: iconCircle,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 14,
                    color: blue,
                  ),
                ),

                const SizedBox(width: 11),

                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
