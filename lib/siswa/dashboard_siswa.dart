
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'notifikasi_siswa.dart';
import 'buat_pengaduan.dart';
import 'riwayat_pengaduan.dart';
import 'profil_siswa.dart';
import 'widgets/bottom_nav_siswa.dart';
import '../constants/app_colors.dart';

class DashboardSiswa extends StatefulWidget { //full karena tampilan halaman dapat berubah
  const DashboardSiswa({super.key});

  @override
  State<DashboardSiswa> createState() => _DashboardSiswaState();
}

class _DashboardSiswaState extends State<DashboardSiswa> {
  int selectedIndex = 0;

  final Color biru = AppColors.biruTua;
  final Color biruMuda = AppColors.biruMuda;

  final supabase = Supabase.instance.client;

  String namaSiswa = 'Siswa'; //menyimpan teks
  String? fotoProfilUrl;

  int jumlahMenunggu = 0; //menyimpan bilangan bulat 
  int jumlahProses = 0;
  int jumlahSelesai = 0;

  bool sedangMemuatNama = true; //menyimpan nilai benar atau salah 
  bool sedangMemuatStatus = true;

  @override
  void initState() {
    super.initState();
    ambilDataDashboard();
  }

  // MENGAMBIL NAMA, FOTO, DAN JUMLAH PENGADUAN
  Future<void> ambilDataDashboard() async {
    try {
      if (mounted) {
        setState(() {
          sedangMemuatNama = true;
          sedangMemuatStatus = true;
        });
      }

      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('Pengguna belum login.');
      }

      // MENGAMBIL DATA AKUN
      final dataAkun = await supabase
          .from('akun')
          .select('id_akun')
          .eq('auth_user_id', user.id)
          .single();

      final idAkun = dataAkun['id_akun'];

      // MENGAMBIL DATA SISWA TERMASUK FOTO PROFIL
      final dataSiswa = await supabase
          .from('siswa')
          .select('id_siswa, nama_siswa, foto_profil')
          .eq('id_akun', idAkun)
          .single();

      final idSiswa = dataSiswa['id_siswa'];

      final nama =
          dataSiswa['nama_siswa']?.toString() ?? 'Siswa';

      // MENGAMBIL FOTO PROFIL DARI STORAGE
      String? urlFoto;

      final pathFoto =
          dataSiswa['foto_profil']?.toString();

      if (pathFoto != null && pathFoto.isNotEmpty) {
        try {
          urlFoto = await supabase.storage
              .from('foto-profil')
              .createSignedUrl(pathFoto, 3600);
        } catch (e) {
          debugPrint('Gagal mengambil foto profil: $e');
        }
      }

      // MENGAMBIL SEMUA PENGADUAN MILIK SISWA
      final dataPengaduan = await supabase
          .from('pengaduan')
          .select('id_pengaduan, status_saat_ini')
          .eq('id_siswa', idSiswa);

      // MENGHITUNG JUMLAH BERDASARKAN STATUS
      int menunggu = 0;
      int proses = 0;
      int selesai = 0;

      for (final pengaduan in dataPengaduan) {
        final status = pengaduan['status_saat_ini']
            ?.toString()
            .trim()
            .toLowerCase();

        if (status == 'menunggu') {
          menunggu++;
        } else if (status == 'proses' || status == 'diproses') {
          proses++;
        } else if (status == 'selesai') {
          selesai++;
        }
      }

      if (!mounted) return;

      setState(() {
        namaSiswa = nama;
        fotoProfilUrl = urlFoto;

        jumlahMenunggu = menunggu;
        jumlahProses = proses;
        jumlahSelesai = selesai;

        sedangMemuatNama = false;
        sedangMemuatStatus = false;
      });

      debugPrint('Jumlah Menunggu: $jumlahMenunggu');
      debugPrint('Jumlah Proses: $jumlahProses');
      debugPrint('Jumlah Selesai: $jumlahSelesai');
      debugPrint('Foto profil: $fotoProfilUrl');
    } catch (e) {
      debugPrint('Gagal mengambil data dashboard: $e');

      if (!mounted) return;

      setState(() {
        sedangMemuatNama = false;
        sedangMemuatStatus = false;
      });
    }
  }

  // NAVIGASI BOTTOM NAV
  Future<void> pilihMenu(int index) async {
    if (index == 1) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const RiwayatPengaduan(),
        ),
      );

      ambilDataDashboard();
    } else if (index == 2) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const ProfilSiswa(),
        ),
      );

      ambilDataDashboard();
    }
  }

  // MEMBUKA RIWAYAT SESUAI STATUS
  Future<void> bukaRiwayat(String status) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RiwayatPengaduan(
          filterAwal: status,
        ),
      ),
    );

    ambilDataDashboard();
  }

  // MEMBUKA HALAMAN BUAT PENGADUAN
  Future<void> bukaBuatPengaduan() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const BuatPengaduan(),
      ),
    );

    ambilDataDashboard();
  }

  // MEMBUKA NOTIFIKASI
  Future<void> bukaNotifikasi() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const NotifikasiSiswa(),
      ),
    );

    ambilDataDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 28, 14, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER / SAPAAN SISWA
              Row(
                children: [
                  // FOTO PROFIL SISWA
                  _buildFotoProfil(),

                  const SizedBox(width: 7),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sedangMemuatNama
                              ? 'Hallo, ...'
                              : 'Hallo, $namaSiswa',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.biruTua,
                          ),
                        ),

                        Text(
                          'SMK Negeri 8 Malang',
                          style: TextStyle(
                            fontSize: 9,
                            color: AppColors.abuAbu,
                          ),
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    onPressed: bukaNotifikasi,
                    icon: const Icon(
                      Icons.notifications_active,
                      color: Color(0xFF35699F),
                      size: 21,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 3),

              // TEKS MOTIVASI
              const Text(
                'Mau menyampaikan pengaduan?\n'
                'Kami siap membantu!',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.blue,
                  height: 1.3,
                ),
              ),

              const SizedBox(height: 22),

              // TOMBOL BUAT PENGADUAN
              SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton.icon(
                  onPressed: bukaBuatPengaduan,
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text(
                    'Buat Pengaduan',
                    style: TextStyle(fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: biru,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // STATUS PENGADUAN
              Row(
                children: [
                  Expanded(
                    child: statusCard(
                      'Menunggu',
                      sedangMemuatStatus
                          ? '...'
                          : jumlahMenunggu.toString(),
                      Icons.access_time_filled,
                      const Color(0xFFB2D3E1),
                      const Color(0xFF35699F),
                      () => bukaRiwayat('Menunggu'),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: statusCard(
                      'Proses',
                      sedangMemuatStatus
                          ? '...'
                          : jumlahProses.toString(),
                      Icons.access_time_filled,
                      const Color(0xFFEFCB78),
                      const Color(0xFFD18B00),
                      () => bukaRiwayat('Proses'),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: statusCard(
                      'Selesai',
                      sedangMemuatStatus
                          ? '...'
                          : jumlahSelesai.toString(),
                      Icons.check_circle,
                      const Color(0xFF7AE77B),
                      const Color(0xFF00B82B),
                      () => bukaRiwayat('Selesai'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 34),

              // BANNER ASPIRAKU
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.biruMuda,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.campaign_rounded,
                      size: 46,
                      color: Color(0xFF35699F),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Aspiraku',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: biru,
                            ),
                          ),

                          const SizedBox(height: 4),

                          const Text(
                            'Dengan melaporkan, kamu ikut '
                            'berperan menciptakan lingkungan '
                            'sekolah yang lebih baik.',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF35699F),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: BottomNav(
        selectedIndex: selectedIndex,
        onTap: pilihMenu,
      ),
    );
  }

  // WIDGET FOTO PROFIL
  Widget _buildFotoProfil() {
    return Container(
      width: 34,
      height: 34,
      decoration: const BoxDecoration(
        color: Color(0xFFE8EFF5),
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: fotoProfilUrl != null
            ? Image.network(
                fotoProfilUrl!,
                width: 34,
                height: 34,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildFotoDefault();
                },
              )
            : _buildFotoDefault(),
      ),
    );
  }

  // FOTO DEFAULT JIKA BELUM ADA FOTO
  Widget _buildFotoDefault() {
    return Icon(
      Icons.account_circle_outlined,
      color: biru,
      size: 27,
    );
  }

  // WIDGET KARTU STATUS
  Widget statusCard(
    String judul,
    String jumlah,
    IconData icon,
    Color warna,
    Color warnaIcon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 68,
        decoration: BoxDecoration(
          color: warna,
          borderRadius: BorderRadius.circular(7),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 2,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: warnaIcon,
              size: 22,
            ),

            const SizedBox(height: 3),

            Text(
              judul,
              style: TextStyle(
                fontSize: 10,
                color: warnaIcon,
              ),
            ),

            const SizedBox(height: 2),

            Text(
              jumlah,
              style: TextStyle(
                fontSize: 10,
                color: warnaIcon,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
