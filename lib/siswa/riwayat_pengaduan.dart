
import 'package:flutter/material.dart';

import 'profil_siswa.dart';
import 'detail_pengaduan.dart';
import 'widgets/bottom_nav_siswa.dart';
import '../constants/app_colors.dart';

// ==================================
// HALAMAN RIWAYAT PENGADUAN
// ==================================

class RiwayatPengaduan extends StatefulWidget {
  final String filterAwal;

  const RiwayatPengaduan({
    super.key,
    this.filterAwal = 'Semua',
  });

  @override
  State<RiwayatPengaduan> createState() =>
      _RiwayatPengaduanState();
}

class _RiwayatPengaduanState
    extends State<RiwayatPengaduan> {

  int selectedIndex = 1;
  late String filterAktif;

  final Color biru = AppColors.biruTua;

  @override
  void initState() {
    super.initState();
    filterAktif = widget.filterAwal;
  }

  // ==================================
  // DATA CONTOH PENGADUAN
  // ==================================

  final List<DataPengaduan> daftarPengaduan = [
    const DataPengaduan(
      judul: 'Kipas Kelas XII-Tkj B Rusak',
      kategori: 'Fasilitas',
      tanggal: '25 Sep 2026',
      status: 'Proses',
      icon: Icons.air,
      deskripsi: 'Kipas kelas tidak berfungsi dengan baik.',
      pengirim: 'Silpi Pipi',
      tanggapan: 'Pengaduan sedang ditangani petugas.',
      foto: '',
    ),

    const DataPengaduan(
      judul: 'Kursi Kelas XII-Rpl B Rusak',
      kategori: 'Fasilitas',
      tanggal: '12 Sep 2026',
      status: 'Proses',
      icon: Icons.chair_alt,
      deskripsi: 'Kursi kelas mengalami kerusakan.',
      pengirim: 'Silpi Pipi',
      tanggapan: 'Petugas sedang memeriksa kondisi kursi.',
      foto: '',
    ),

    const DataPengaduan(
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

    const DataPengaduan(
      judul: 'Meja Kelas Xl-Metro B Rusak',
      kategori: 'Fasilitas',
      tanggal: '07 Oct 2026',
      status: 'Menunggu',
      icon: Icons.table_restaurant,
      deskripsi: 'Meja kelas mengalami kerusakan.',
      pengirim: 'Silpi Pipi',
      tanggapan: 'Belum ada tanggapan dari petugas.',
      foto: '',
    ),
  ];

  // ==================================
  // WARNA STATUS
  // ==================================

  Color warnaStatus(String status) {
    if (status == 'Selesai') {
      return const Color(0xFF4DDB5B);
    } else if (status == 'Proses') {
      return const Color(0xFFE9B94E);
    } else {
      return const Color(0xFF8ABDD1);
    }
  }

  // ==================================
  // FILTER DATA PENGADUAN
  // ==================================

  List<DataPengaduan> get daftarFilter {
    if (filterAktif == 'Semua') {
      return daftarPengaduan;
    }

    return daftarPengaduan
        .where((data) => data.status == filterAktif)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(
                14, 18, 14, 18,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.arrow_back,
                      color: biru,
                    ),
                  ),

                  Text(
                    'Riwayat Pengaduan',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: biru,
                    ),
                  ),
                ],
              ),
            ),

            // FILTER STATUS
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
              ),
              child: Row(
                children: [
                  filterButton('Semua'),
                  filterButton('Menunggu'),
                  filterButton('Proses'),
                  filterButton('Selesai'),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // DAFTAR PENGADUAN
            Expanded( // code ini itu buat kalau nanti data nya kosong muncul belum ada pengaduan tapi kalau ada data langsung di tampilkan listview.builder
  child: daftarFilter.isEmpty
      ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inbox_outlined,
                size: 65,
                color: AppColors.biruMuda,
              ),
              const SizedBox(height: 12),
              Text(
                'Belum ada pengaduan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.biruTua,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Pengaduan dengan status ini belum tersedia.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        )
      : ListView.builder(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
          ),
          itemCount: daftarFilter.length,
          itemBuilder: (context, index) {
            final data = daftarFilter[index];
            return kartuPengaduan(data);
          },
        ),
),
          ],
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: BottomNav(
        selectedIndex: selectedIndex,
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfilSiswa(),
              ),
            );
          }
        },
      ),
    );
  }

  // ==================================
  // TOMBOL FILTER
  // ==================================

  Widget filterButton(String nama) {
    bool aktif = filterAktif == nama;

    return GestureDetector(
      onTap: () {
        setState(() {
          filterAktif = nama;
        });
      },

      child: Container(
        margin: const EdgeInsets.only(right: 7),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: aktif
              ? AppColors.biruMuda
              : Colors.white,

          border: Border.all(
            color: aktif
                ? AppColors.biruMuda
                : const Color(0xFFD4DEDF),
          ),

          borderRadius: BorderRadius.circular(20),
        ),

        child: Text(
          nama,
          style: TextStyle(
            fontSize: 11,
            color: aktif ? Colors.white : Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ==================================
  // KARTU PENGADUAN
  // ==================================

  Widget kartuPengaduan(DataPengaduan data) {
    return GestureDetector(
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
        padding: const EdgeInsets.all(9),

        decoration: BoxDecoration(
          color: const Color(0xFFF3F8F8),
          border: Border.all(
            color: const Color(0xFFD1DCDC),
          ),
          borderRadius: BorderRadius.circular(9),
        ),

        child: Row(
          children: [

            // IKON KATEGORI
            CircleAvatar(
              radius: 20,
              backgroundColor: const Color(0xFFB2D3E1),
              child: Icon(
                data.icon,
                color: AppColors.biruTua,
                size: 22,
              ),
            ),

            const SizedBox(width: 9),

            // INFORMASI PENGADUAN
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    data.judul,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: biru,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    data.kategori,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.black87,
                    ),
                  ),

                  Text(
                    data.tanggal,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            // STATUS PENGADUAN
            Column(
              children: [

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),

                  decoration: BoxDecoration(
                    color: warnaStatus(data.status),
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: Text(
                    data.status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 5),

                const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF35699F),
                  size: 17,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
