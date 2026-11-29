
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'daftar_tugas.dart';
import 'notifikasi_guru.dart';
import '../screens/siswa/konfirmasi_logout.dart';

/// Halaman Profil Petugas
class ProfilGuru extends StatefulWidget {
  const ProfilGuru({super.key});

  @override
  State<ProfilGuru> createState() => _ProfilGuruState();
}

class _ProfilGuruState extends State<ProfilGuru> {
  // ===== WARNA =====
  static const Color navy = Color(0xFF243A9B);
  static const Color blue = Color(0xFF3368A0);
  static const Color blueIcon = Color(0xFF2F63A0);
  static const Color navInactive = Color(0xFF5FA3C7);
  static const Color cardBg = Color(0xFFEEF4F5);
  static const Color cardBorder = Color(0xFF4F7DAF);
  static const Color divider = Color(0xFFD5E0E0);
  static const Color textDark = Color(0xFF333333);

  // ===== DATA PROFIL =====
  String nama = '-';
  String idPetugas = '-';
  String username = '-';
  String nip = '-';
  String jabatan = '-';
  String email = '-';

  // URL foto profil dari Supabase Storage
  String? urlFotoProfil;

  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _muatProfil();
  }

  // ================= AMBIL DATA SUPABASE =================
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

      // 1. Ambil akun berdasarkan auth_user_id
      final akun = await supabase
          .from('akun')
          .select('id_akun, username, email')
          .eq('auth_user_id', user.id)
          .maybeSingle();

      if (akun == null) {
        throw Exception('Data akun tidak ditemukan.');
      }

      final idAkun = akun['id_akun'];

      // 2. Ambil data petugas beserta foto profil
      final petugas = await supabase
          .from('petugas')
          .select(
            'id_petugas, nama_petugas, nip, jabatan, foto_profil',
          )
          .eq('id_akun', idAkun)
          .maybeSingle();

      if (petugas == null) {
        throw Exception('Data petugas tidak ditemukan.');
      }

      // 3. Ambil path foto dari database
      final pathFoto = petugas['foto_profil']?.toString();

      String? fotoUrl;

      // 4. Buat signed URL jika petugas memiliki foto
      if (pathFoto != null && pathFoto.trim().isNotEmpty) {
        try {
          fotoUrl = await supabase.storage
              .from('foto-profil')
              .createSignedUrl(pathFoto, 3600);
        } catch (e) {
          debugPrint('Gagal mengambil foto profil petugas: $e');
          fotoUrl = null;
        }
      }

      if (!mounted) return;

      // 5. Tampilkan data profil
      setState(() {
        nama = (petugas['nama_petugas'] ?? '-').toString();
        idPetugas = (petugas['id_petugas'] ?? '-').toString();
        username = (akun['username'] ?? '-').toString();
        nip = (petugas['nip'] ?? '-').toString();
        jabatan = (petugas['jabatan'] ?? '-').toString();
        email = (akun['email'] ?? '-').toString();

        urlFotoProfil = fotoUrl;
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
                        const SizedBox(height: 31),
                        _buildAvatarRow(),
                        const SizedBox(height: 43),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                          ),
                          child: _buildInfoCard(),
                        ),
                        const SizedBox(height: 52),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 23,
                          ),
                          child: _buildLogoutButton(context),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
      ),
      bottomNavigationBar: _buildBottomNav(context),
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
              errorMessage ?? 'Gagal memuat profil.',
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

  // ================= AVATAR DEFAULT =================
  Widget _buildAvatarFallback() {
    return Container(
      width: 72,
      height: 72,
      decoration: const BoxDecoration(
        color: Color(0xFF47494C),
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: Stack(
          children: [
            Positioned(
              left: 22,
              top: 15,
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFFC8C9CB),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              left: 10,
              top: 52,
              child: Container(
                width: 52,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFC8C9CB),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.elliptical(26, 20),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= AVATAR + NAMA =================
  Widget _buildAvatarRow() {
    return Padding(
      padding: const EdgeInsets.only(left: 45),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: ClipOval(
              child: urlFotoProfil != null
                  ? Image.network(
                      urlFotoProfil!,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildAvatarFallback();
                      },
                    )
                  : _buildAvatarFallback(),
            ),
          ),
          const SizedBox(width: 25),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: blue,
                    height: 1.2,
                  ),
                ),
                Text(
                  'ID Petugas: $idPetugas',
                  style: const TextStyle(
                    fontSize: 13,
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

  // ================= KARTU INFO =================
  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      height: 181,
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
          _line(44),
          _line(90),
          _line(132),

          // Username
          _text('Username', 29, 17, _label),
          _text(':', 29, 101, _label),
          _text(
            username,
            31,
            116,
            const TextStyle(
              fontSize: 13,
              color: textDark,
              height: 1.2,
            ),
          ),

          // NIP
          _text('NIP', 66, 17, _label),
          _text(':', 74, 101, _label),
          _text(nip, 74, 116, _valueBlue),

          // Jabatan
          _text('Jabatan', 109, 17, _label),
          _text(':', 115, 101, _label),
          _text(jabatan, 111, 116, _valueBlue),

          // Email
          _text('Email', 154, 17, _label),
          _text(':', 159, 101, _label),
          _text(
            email,
            154,
            116,
            const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: blue,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  static const TextStyle _label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: navy,
    height: 1.2,
  );

  static const TextStyle _valueBlue = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w700,
    color: blue,
    height: 1.2,
  );

  Widget _line(double y) {
    return Positioned(
      top: y,
      left: 17,
      right: 15,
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

  // ================= LOG OUT =================
  Widget _buildLogoutButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 40,
      decoration: BoxDecoration(
        color: blue,
        borderRadius: BorderRadius.circular(7),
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
          borderRadius: BorderRadius.circular(7),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const KonfirmasiLogout(),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(left: 81),
            child: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: Color(0xFF8AB4D9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.exit_to_app,
                    size: 15,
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

  // ================= BOTTOM NAV =================
  Widget _buildBottomNav(BuildContext context) {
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
          _navItem(Icons.home_filled, 38, navInactive, () {
            Navigator.maybePop(context);
          }),
          _navItem(Icons.assignment_turned_in, 32, navInactive, () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                settings: const RouteSettings(
                  name: '/petugas/daftar-tugas',
                ),
                builder: (_) => const DaftarTugas(),
              ),
            );
          }),
          _navItem(Icons.notifications, 32, navInactive, () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                settings: const RouteSettings(
                  name: '/petugas/notifikasi',
                ),
                builder: (_) => const PetugasNotifikasiPage(),
              ),
            );
          }),
          _navItem(Icons.account_circle, 32, blueIcon, () {}),
        ],
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    double size,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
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
}
