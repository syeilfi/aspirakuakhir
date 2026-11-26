
import 'package:flutter/material.dart';
import 'notifikasi_siswa.dart';
import 'buat_pengaduan.dart';
import 'riwayat_pengaduan.dart';
import 'profil_siswa.dart';
import 'widgets/bottom_nav_siswa.dart';
import '../constants/app_colors.dart';
import '../constants/app_fonts.dart';

class DashboardSiswa extends StatefulWidget {
  const DashboardSiswa({super.key});

  @override
  State<DashboardSiswa> createState() => _DashboardSiswaState();
}

class _DashboardSiswaState extends State<DashboardSiswa> {
  int selectedIndex = 0;

  final Color biru = AppColors.biruTua;
  final Color biruMuda = AppColors.biruMuda;

  // NAVIGASI BOTTOM NAV
  void pilihMenu(int index) {
  if (index == 1) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RiwayatPengaduan(),
      ),
    );
  } else if (index == 2) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfilSiswa(),
      ),
    );
  }
}

  // MEMBUKA RIWAYAT SESUAI STATUS
  void bukaRiwayat(String status) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RiwayatPengaduan(
          filterAwal: status,
        ),
      ),
    );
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
                  Icon(
                    Icons.account_circle_outlined,
                    color: biru,
                    size: 27,
                  ),

                  const SizedBox(width: 7),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hallo, User',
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
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const NotifikasiSiswa(),
                        ),
                      );
                    },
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

              Text(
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
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const BuatPengaduan(),
                      ),
                    );
                  },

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
                      '1',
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
                      '2',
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
                      '1',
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
