
import 'package:flutter/material.dart';
import 'profil_siswa.dart';
import 'widgets/bottom_nav_siswa.dart';

class DataPengaduan {
  final String judul;
  final String kategori;
  final String tanggal;
  final String status;
  final IconData icon;
  final String deskripsi;
  final String pengirim;
  final String tanggapan;
  final String foto;

  const DataPengaduan({
    required this.judul,
    required this.kategori,
    required this.tanggal,
    required this.status,
    required this.icon,
    required this.deskripsi,
    required this.pengirim,
    required this.tanggapan,
    required this.foto,
  });
}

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

  final Color biru = const Color(0xFF293B95);
  final Color biruMuda = const Color(0xFF65A9C3);

  @override
  void initState() {
    super.initState();
    filterAktif = widget.filterAwal;
  }

  // DATA CONTOH PENGADUAN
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

  // WARNA STATUS
  Color warnaStatus(String status) {
    if (status == 'Selesai') {
      return const Color(0xFF4DDB5B);
    } else if (status == 'Proses') {
      return const Color(0xFFE9B94E);
    } else {
      return const Color(0xFF8ABDD1);
    }
  }

  // FILTER DATA PENGADUAN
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
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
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
              padding: const EdgeInsets.symmetric(horizontal: 14),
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
            Expanded(
              child: ListView.builder(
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

  // TOMBOL FILTER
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
          color: aktif ? const Color(0xFF65A9C3) : Colors.white,
          border: Border.all(
            color: aktif
                ? const Color(0xFF65A9C3)
                : const Color(0xFFD4DEDF),
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          nama,
          style: TextStyle(
            fontSize: 9,
            color: aktif ? Colors.white : Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // KARTU PENGADUAN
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
            CircleAvatar(
              radius: 17,
              backgroundColor: const Color(0xFFB2D3E1),
              child: Icon(
                data.icon,
                color: const Color(0xFF293B95),
                size: 19,
              ),
            ),

            const SizedBox(width: 9),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.judul,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: biru,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    data.kategori,
                    style: const TextStyle(
                      fontSize: 8,
                      color: Colors.black87,
                    ),
                  ),

                  Text(
                    data.tanggal,
                    style: const TextStyle(
                      fontSize: 8,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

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

// ==================================
// HALAMAN DETAIL PENGADUAN
// ==================================

class DetailPengaduan extends StatelessWidget {
  final DataPengaduan data;

  const DetailPengaduan({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final Color biru = const Color(0xFF293B95);

    Color warnaStatus = data.status == 'Selesai'
        ? const Color(0xFF4DDB5B)
        : data.status == 'Proses'
            ? const Color(0xFFE9B94E)
            : const Color(0xFF8ABDD1);

    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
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
                    'Detail Pengaduan',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: biru,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F8F8),
                    border: Border.all(
                      color: const Color(0xFFD1DCDC),
                    ),
                    borderRadius: BorderRadius.circular(9),
                  ),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // IDENTITAS PENGADUAN
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 21,
                            backgroundColor:
                                const Color(0xFFB2D3E1),
                            child: Icon(
                              data.icon,
                              color: biru,
                              size: 24,
                            ),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data.judul,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: biru,
                                  ),
                                ),

                                Text(
                                  data.kategori,
                                  style: const TextStyle(
                                    fontSize: 8,
                                    color: Colors.black54,
                                  ),
                                ),

                                Text(
                                  data.tanggal,
                                  style: const TextStyle(
                                    fontSize: 8,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: warnaStatus,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              data.status,
                              style: const TextStyle(
                                fontSize: 8,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const Divider(height: 25),

                      Text(
                        'Informasi Pengaduan',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: biru,
                        ),
                      ),

                      const SizedBox(height: 14),

                      barisInformasi(
                        'Kategori:',
                        data.kategori,
                        biru,
                      ),

                      const SizedBox(height: 10),

                      barisInformasi(
                        'Deskripsi:',
                        data.deskripsi,
                        biru,
                      ),

                      const SizedBox(height: 14),

                      Text(
                        'Foto Bukti:',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: biru,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Container(
                        height: 100,
                        width: 110,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE1EAEA),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.image_outlined,
                          color: Color(0xFF65A9C3),
                          size: 35,
                        ),
                      ),

                      const SizedBox(height: 15),

                      barisInformasi(
                        'Dikirim Oleh:',
                        data.pengirim,
                        biru,
                      ),

                      const Divider(height: 25),

                      Text(
                        'Tanggapan Terbaru',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: biru,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        'Petugas Sapras:',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: biru,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        data.tanggapan,
                        style: const TextStyle(
                          fontSize: 9,
                          color: Colors.black87,
                        ),
                      ),

                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // BARIS INFORMASI DETAIL
  Widget barisInformasi(
    String judul,
    String isi,
    Color biru,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 75,
          child: Text(
            judul,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: biru,
            ),
          ),
        ),

        Expanded(
          child: Text(
            isi,
            style: const TextStyle(
              fontSize: 9,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
