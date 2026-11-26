
import 'package:flutter/material.dart';

import 'dashboard_siswa.dart';
import 'riwayat_pengaduan.dart';
import 'profil_siswa.dart';
import 'detail_pengaduan.dart';
import 'widgets/bottom_nav_siswa.dart';

class NotifikasiSiswa extends StatelessWidget {
  const NotifikasiSiswa({super.key});

  static const Color biru = Color(0xFF243A9B);
  static const Color biruMuda = Color(0xFF65A9C3);
  static const Color cardBg = Color(0xFFF1F6F6);
  static const Color cardBorder = Color(0xFFD5E0E0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TOMBOL KEMBALI
            Padding(
              padding: const EdgeInsets.only(
                left: 15,
                top: 12,
              ),
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Icon(
                  Icons.arrow_back,
                  color: biru,
                  size: 25,
                ),
              ),
            ),

            // JUDUL
            const Padding(
              padding: EdgeInsets.only(
                left: 25,
                top: 12,
                bottom: 30,
              ),
              child: Text(
                'Notifikasi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: biru,
                ),
              ),
            ),

            // DAFTAR NOTIFIKASI
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                ),
                children: [

                  // NOTIFIKASI KIPAS
                  kartuNotifikasi(
                    context: context,
                    judul: 'Status Berubah',
                    deskripsi:
                        'Pengaduan Kipas Kelas XII-TKJ B telah berubah menjadi Diproses oleh Admin.',
                    waktu: '12 Sep 2026, 09:12',
                    warna: const Color(0xFFE5B84B),
                    data: const DataPengaduan(
                      judul: 'Kipas Kelas XII-Tkj B Rusak',
                      kategori: 'Fasilitas',
                      tanggal: '25 Sep 2026',
                      status: 'Proses',
                      icon: Icons.air,
                      deskripsi:
                          'Kipas kelas tidak berfungsi dengan baik.',
                      pengirim: 'Silpi Pipi',
                      tanggapan:
                          'Pengaduan sedang ditangani petugas.',
                      foto: '',
                    ),
                  ),

                  // NOTIFIKASI LAMPU
                  kartuNotifikasi(
                    context: context,
                    judul: 'Status Berubah',
                    deskripsi:
                        'Pengaduan Lampu Kelas XII-ELIN A telah berubah menjadi Selesai oleh Admin.',
                    waktu: '20 Sep 2026, 12:12',
                    warna: const Color(0xFF4DDB5B),
                    data: const DataPengaduan(
                      judul: 'Lampu Kelas XII-Elin A Rusak',
                      kategori: 'Fasilitas',
                      tanggal: '25 Sep 2026',
                      status: 'Selesai',
                      icon: Icons.lightbulb,
                      deskripsi:
                          'Lampu di kelas XII Elin B rusak mulai 2 hari yang lalu. Mohon segera diperbaiki karena minim pencahayaan saat pembelajaran.',
                      pengirim: 'Adinda Azahrah',
                      tanggapan:
                          'Lampu sudah diperbaiki, bisa digunakan kembali semoga nyaman.',
                      foto: '',
                    ),
                  ),

                  // NOTIFIKASI PENGADUAN DITERIMA
                  kartuNotifikasi(
                    context: context,
                    judul: 'Pengaduan Diterima',
                    deskripsi:
                        'Pengaduan kamu berhasil dikirim.',
                    waktu: 'Kemarin',
                    warna: biruMuda,
                    data: const DataPengaduan(
                      judul: 'Meja Kelas Xl-Metro B Rusak',
                      kategori: 'Fasilitas',
                      tanggal: '07 Oct 2026',
                      status: 'Menunggu',
                      icon: Icons.table_restaurant,
                      deskripsi:
                          'Meja kelas mengalami kerusakan.',
                      pengirim: 'Silpi Pipi',
                      tanggapan:
                          'Belum ada tanggapan dari petugas.',
                      foto: '',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // BOTTOM NAVIGATION SISWA
      bottomNavigationBar: BottomNav(
        selectedIndex: 0,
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
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfilSiswa(),
              ),
            );
          }
        },
      ),
    );
  }

  // KARTU NOTIFIKASI
  Widget kartuNotifikasi({
    required BuildContext context,
    required String judul,
    required String deskripsi,
    required String waktu,
    required Color warna,
    required DataPengaduan data,
  }) {
    return GestureDetector(
      // BUKA DETAIL PENGADUAN
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailPengaduan(
              data: data,
            ),
          ),
        );
      },

      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(
          horizontal: 9,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: cardBorder,
            width: 1,
          ),
        ),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // IKON NOTIFIKASI
            Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: Color(0xFFDCEAF0),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bookmark_border,
                color: biru,
                size: 19,
              ),
            ),

            const SizedBox(width: 8),

            // ISI NOTIFIKASI
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: biru,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    deskripsi,
                    style: const TextStyle(
                      fontSize: 8,
                      color: Colors.black87,
                      height: 1.2,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    waktu,
                    style: const TextStyle(
                      fontSize: 7,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 5),

            // PENANDA NOTIFIKASI
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: warna,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
