
import 'package:flutter/material.dart';
import 'tambah_siswa.dart';
import 'tambah_guru.dart';
import 'daftar_siswa.dart';
import 'daftar_guru.dart';
import 'daftar_pengaduan.dart';
import 'notifikasi_admin.dart';
import 'profil_admin.dart';
import 'widgets/bottom_nav_admin.dart';

class DashboardAdmin extends StatelessWidget {
  const DashboardAdmin({super.key});

  final Color biru = const Color(0xFF293B95);
  final Color biruMuda = const Color(0xFF65A9C3);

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
                      '12',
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
                      '38',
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
                      '75',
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

              // STATISTIK ADUAN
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
                      'Statistika Aduan Bulanan',
                      style: TextStyle(
                        color: biru,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 115,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Column(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text('40', style: TextStyle(fontSize: 9)),
                              Text('30', style: TextStyle(fontSize: 9)),
                              Text('20', style: TextStyle(fontSize: 9)),
                              Text('10', style: TextStyle(fontSize: 9)),
                              Text('0', style: TextStyle(fontSize: 9)),
                            ],
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              children: [
                                Expanded(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceAround,
                                    children: [
                                      tinggiGrafik(18),
                                      tinggiGrafik(60),
                                      tinggiGrafik(65),
                                      tinggiGrafik(70),
                                      tinggiGrafik(42),
                                      tinggiGrafik(80),
                                      tinggiGrafik(80),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 5),
                                const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    Text('Jan', style: TextStyle(fontSize: 9)),
                                    Text('Feb', style: TextStyle(fontSize: 9)),
                                    Text('Mar', style: TextStyle(fontSize: 9)),
                                    Text('Apr', style: TextStyle(fontSize: 9)),
                                    Text('Mei', style: TextStyle(fontSize: 9)),
                                    Text('Jun', style: TextStyle(fontSize: 9)),
                                    Text('Jul', style: TextStyle(fontSize: 9)),
                                  ],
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

              const SizedBox(height: 18),

              // KATEGORI TERBANYAK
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
                      'Kategori Terbanyak',
                      style: TextStyle(
                        color: biru,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    kategoriItem(Icons.chair, 'Kursi', '13'),
                    kategoriItem(Icons.table_restaurant, 'Meja', '10'),
                    kategoriItem(Icons.lightbulb, 'Lampu', '7'),
                    kategoriItem(Icons.toys, 'Kipas', '8'),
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
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DaftarSiswa(),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: menuData(
                      Icons.person,
                      'Data\nGuru',
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DaftarGuru(),
                          ),
                        );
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
            // Tetap di Dashboard Admin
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

  // NAVIGASI KE DAFTAR PENGADUAN
  void bukaDaftarPengaduan(
    BuildContext context, {
    String status = 'Semua',
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DaftarPengaduan(
          filterAwal: status,
        ),
      ),
    );
  }

  // KARTU STATUS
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
              style: TextStyle(color: warnaIcon, fontSize: 12),
            ),
            Text(
              jumlah,
              style: TextStyle(color: warnaIcon, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // BATANG GRAFIK
  Widget tinggiGrafik(double tinggi) {
    return Container(
      width: 13,
      height: tinggi,
      decoration: BoxDecoration(
        color: const Color(0xFF5791B5),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  // ITEM KATEGORI
  Widget kategoriItem(IconData icon, String nama, String jumlah) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFCAD8DE)),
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
        ],
      ),
    );
  }

  // MENU DATA
  Widget menuData(IconData icon, String judul, VoidCallback aksi) {
    return InkWell(
      onTap: aksi,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 105,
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
              size: 48,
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
          ],
        ),
      ),
    );
  }

  // PESAN
  void tampilPesan(BuildContext context, String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }
}
