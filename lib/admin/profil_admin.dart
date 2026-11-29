
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dashboard_admin.dart';
import 'daftar_pengaduan.dart';
import 'notifikasi_admin.dart';
import 'widgets/bottom_nav_admin.dart';
import 'package:aspiraku/screens/siswa/konfirmasi_logout.dart';

/// Halaman Profil Admin
class ProfilAdmin extends StatefulWidget {
  const ProfilAdmin({super.key});

  @override
  State<ProfilAdmin> createState() => _ProfilAdminState();
}

class _ProfilAdminState extends State<ProfilAdmin> {
  // WARNA
  static const Color navy = Color(0xFF243A9B);
  static const Color blue = Color(0xFF3368A0);
  static const Color cardBg = Color(0xFFEEF4F5);
  static const Color cardBorder = Color(0xFF4F7DAF);
  static const Color divider = Color(0xFFD5E0E0);
  static const Color textDark = Color(0xFF333333);
  static const Color iconCircle = Color(0xFF7FB1DB);

  // DATA ADMIN DARI SUPABASE
  String nama = '-';
  String peran = 'Administrator';
  String username = '-';
  String email = '-';
  String nip = '-';
  String jabatan = '-';

  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _muatProfil();
  }

  // ================= AMBIL DATA ADMIN =================
  Future<void> _muatProfil() async {
    try {
      setState(() {
        loading = true;
        errorMessage = null;
      });

      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception(
          'Sesi login tidak ditemukan. Silakan login kembali.',
        );
      }

      // 1. Ambil akun berdasarkan pengguna yang sedang login
      final akun = await supabase
          .from('akun')
          .select('id_akun, username, email, role')
          .eq('auth_user_id', user.id)
          .maybeSingle();

      if (akun == null) {
        throw Exception('Data akun Admin tidak ditemukan.');
      }

      // Pastikan akun yang login adalah Admin
      final role = (akun['role'] ?? '').toString().toLowerCase();

      if (role != 'admin') {
        throw Exception('Akun ini bukan akun Administrator.');
      }

      final idAkun = akun['id_akun'];

      // 2. Ambil data Admin berdasarkan id_akun
      final admin = await supabase
          .from('admin')
          .select('id_admin, nama_admin, nip, jabatan, email')
          .eq('id_akun', idAkun)
          .maybeSingle();

      if (admin == null) {
        throw Exception('Data Admin tidak ditemukan.');
      }

      if (!mounted) return;

      // 3. Masukkan data Supabase ke tampilan
      setState(() {
        nama = (admin['nama_admin'] ?? '-').toString();
        username = (akun['username'] ?? '-').toString();

        // Email utama diambil dari tabel akun.
        // Jika kosong, gunakan email dari tabel admin.
        final emailAkun = (akun['email'] ?? '').toString();
        final emailAdmin = (admin['email'] ?? '').toString();

        email = emailAkun.isNotEmpty ? emailAkun : emailAdmin;

        nip = (admin['nip'] ?? '-').toString();
        jabatan = (admin['jabatan'] ?? 'Administrator').toString();
        peran = 'Administrator';

        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: loading
            ? const Center(
                child: CircularProgressIndicator(color: navy),
              )
            : errorMessage != null
                ? _buildError()
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 30),

                        _buildTopBar(context),

                        const SizedBox(height: 32),

                        _buildAvatarRow(),

                        const SizedBox(height: 33),

                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 25,
                          ),
                          child: _buildInfoCard(),
                        ),

                        const SizedBox(height: 35),

                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 21,
                          ),
                          child: _buildLogoutButton(context),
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
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const NotifikasiAdmin(),
              ),
            );
          }
        },
      ),
    );
  }

  // ================= ERROR =================
  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 45,
              color: Colors.red,
            ),

            const SizedBox(height: 12),

            Text(
              errorMessage ?? 'Gagal memuat profil Admin.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: textDark,
              ),
            ),

            const SizedBox(height: 18),

            ElevatedButton(
              onPressed: _muatProfil,
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // ================= TOP BAR =================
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

  // ================= AVATAR DAN NAMA =================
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

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: blue,
                    height: 1.2,
                  ),
                ),

                Text(
                  peran,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: textDark,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= KARTU INFORMASI =================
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
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  // ================= TOMBOL LOG OUT =================
  Widget _buildLogoutButton(BuildContext context) {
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
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const KonfirmasiLogout(),
              ),
            );
          },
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
                  child: const Icon(
                    Icons.exit_to_app,
                    size: 14,
                    color: blue,
                  ),
                ),

                const SizedBox(width: 11),

                const Text(
                  'Log Out',
                  style: TextStyle(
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
