
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:aspiraku/screens/siswa/konfirmasi_logout.dart';
import 'dashboard_siswa.dart';
import 'riwayat_pengaduan.dart';
import 'widgets/bottom_nav_siswa.dart';

class ProfilSiswa extends StatefulWidget {
  const ProfilSiswa({super.key});

  @override
  State<ProfilSiswa> createState() => _ProfilSiswaState();
}

class _ProfilSiswaState extends State<ProfilSiswa> {
  // WARNA
  static const Color navy = Color(0xFF243A9B);
  static const Color blue = Color(0xFF3368A0);
  static const Color cardBg = Color(0xFFEEF4F5);
  static const Color cardBorder = Color(0xFF4F7DAF);
  static const Color divider = Color(0xFFD5E0E0);
  static const Color textDark = Color(0xFF333333);
  static const Color iconCircle = Color(0xFF7FB1DB);

  final supabase = Supabase.instance.client;

  String nama = 'Memuat...';
  String idSiswa = '-';
  String username = '-';
  String nisn = '-';
  String kelas = '-';
  String email = '-';

  // URL FOTO PROFIL
  String? fotoProfilUrl;

  bool sedangMemuat = true;
  String? pesanError;

  @override
  void initState() {
    super.initState();
    ambilDataProfil();
  }

  // MENGAMBIL DATA PROFIL DARI SUPABASE
  Future<void> ambilDataProfil() async {
    try {
      setState(() {
        sedangMemuat = true;
        pesanError = null;
      });

      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Pengguna belum login.');
      }

      // AMBIL DATA AKUN
      final dataAkun = await supabase
          .from('akun')
          .select('id_akun, username, email')
          .eq('auth_user_id', user.id)
          .single();

      final idAkun = dataAkun['id_akun'];

      // AMBIL DATA SISWA TERMASUK FOTO PROFIL
      final dataSiswa = await supabase
          .from('siswa')
          .select(
            'id_siswa, nama_siswa, nisn, email, id_kelas, foto_profil',
          )
          .eq('id_akun', idAkun)
          .single();

      // AMBIL FOTO PROFIL DARI STORAGE
      String? urlFoto;

      final pathFoto = dataSiswa['foto_profil']?.toString();

      if (pathFoto != null && pathFoto.isNotEmpty) {
        try {
          urlFoto = await supabase.storage
              .from('foto-profil')
              .createSignedUrl(pathFoto, 3600);
        } catch (e) {
          debugPrint('Gagal mengambil foto profil: $e');
        }
      }

      // AMBIL DATA KELAS DAN JURUSAN
      String namaKelas = '-';

      if (dataSiswa['id_kelas'] != null) {
        final dataKelas = await supabase
            .from('kelas')
            .select('tingkat, nama_kelas, jurusan(nama_jurusan)')
            .eq('id_kelas', dataSiswa['id_kelas'])
            .maybeSingle();

        if (dataKelas != null) {
          final tingkat =
              dataKelas['tingkat']?.toString() ?? '';

          final namaRombel =
              dataKelas['nama_kelas']?.toString() ?? '';

          final dataJurusan = dataKelas['jurusan'];

          final namaJurusan = dataJurusan is Map
              ? (dataJurusan['nama_jurusan'] ?? '').toString()
              : '';

          namaKelas = formatNamaKelas(
            tingkat,
            namaRombel,
            namaJurusan,
          );
        }
      }

      if (!mounted) return;

      setState(() {
        nama = dataSiswa['nama_siswa']?.toString() ?? '-';
        idSiswa = dataSiswa['id_siswa']?.toString() ?? '-';
        username = dataAkun['username']?.toString() ?? '-';
        nisn = dataSiswa['nisn']?.toString() ?? '-';
        kelas = namaKelas;
        fotoProfilUrl = urlFoto;

        email = (dataSiswa['email'] ??
                dataAkun['email'] ??
                user.email ??
                '-')
            .toString();

        sedangMemuat = false;
      });

      debugPrint('Profil siswa berhasil dimuat.');
      debugPrint('Nama siswa: $nama');
      debugPrint('Kelas siswa: $kelas');
      debugPrint('Foto profil: $fotoProfilUrl');
    } catch (e) {
      debugPrint('Gagal mengambil profil siswa: $e');

      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
        pesanError = e.toString();
      });
    }
  }

  // FORMAT NAMA KELAS
  String formatNamaKelas(
    String tingkat,
    String namaRombel,
    String namaJurusan,
  ) {
    final t = tingkat.trim();
    final rombel = namaRombel.trim();
    final jurusan = namaJurusan.trim();

    if (rombel.isEmpty) return '-';

    return [
      t,
      jurusan,
      rombel,
    ].where((bagian) => bagian.isNotEmpty).join(' ');
  }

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

              // TOP BAR
              _buildTopBar(context),

              const SizedBox(height: 32),

              // FOTO DAN IDENTITAS SISWA
              _buildAvatarRow(),

              const SizedBox(height: 33),

              // KARTU INFORMASI
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: _buildInfoCard(),
              ),

              // PESAN ERROR
              if (pesanError != null)
                Padding(
                  padding: const EdgeInsets.only(
                    left: 25,
                    right: 25,
                    top: 12,
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Data profil gagal dimuat.',
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 11,
                        ),
                      ),
                      TextButton(
                        onPressed: ambilDataProfil,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 40),

              // TOMBOL LOG OUT
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 21),
                child: _buildButton(
                  context,
                  label: 'Log Out',
                  icon: Icons.logout,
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

      // BOTTOM NAVIGATION SISWA
      bottomNavigationBar: BottomNav(
        selectedIndex: 2,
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

  // FOTO DAN NAMA SISWA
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
              child: fotoProfilUrl != null
                  ? Image.network(
                      fotoProfilUrl!,
                      width: 76,
                      height: 76,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildAvatarDefault();
                      },
                    )
                  : _buildAvatarDefault(),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sedangMemuat ? 'Memuat...' : nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: blue,
                    height: 1.2,
                  ),
                ),
                Text(
                  'ID Siswa: $idSiswa',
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

  // FOTO DEFAULT JIKA BELUM ADA FOTO
  Widget _buildAvatarDefault() {
    return Stack(
      children: [
        Positioned(
          left: 23,
          top: 12,
          child: Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: Color(0xFFC8C9CB),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Positioned(
          left: 10,
          top: 49,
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
    );
  }

  // KARTU INFORMASI SISWA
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
      child: sedangMemuat
          ? const Center(
              child: CircularProgressIndicator(
                color: navy,
              ),
            )
          : Stack(
              children: [
                _line(47),
                _line(94),
                _line(140),

                // USERNAME
                _text('Username', 31, 18, _label),
                _text(':', 31, 108, _label),
                _text(username, 31, 122, _value),

                // NISN
                _text('NISN', 78, 18, _label),
                _text(':', 78, 108, _label),
                _text(nisn, 78, 122, _value),

                // KELAS
                _text('Kelas', 124, 18, _label),
                _text(':', 124, 108, _label),
                _text(kelas, 124, 122, _value),

                // EMAIL
                _text('Email', 167, 18, _label),
                _text(':', 167, 108, _label),
                _text(email, 167, 122, _value),
              ],
            ),
    );
  }

  // STYLE LABEL
  static const TextStyle _label = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w700,
    color: navy,
    height: 1.2,
  );

  // STYLE ISI INFORMASI
  static const TextStyle _value = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w700,
    color: blue,
    height: 1.2,
  );

  // GARIS PEMISAH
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

  // TEKS INFORMASI
  Widget _text(
    String t,
    double cy,
    double left,
    TextStyle style,
  ) {
    return Positioned(
      top: cy - 7.5,
      left: left,
      right: left == 122 ? 8 : null,
      child: Text(
        t,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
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
