
import 'package:flutter/material.dart';
import 'daftar_pengaduan.dart';
import 'detail_penugasan_admin.dart';
import 'widgets/bottom_nav_admin.dart';

class NotifikasiAdmin extends StatefulWidget {
  const NotifikasiAdmin({super.key});

  @override
  State<NotifikasiAdmin> createState() => _NotifikasiAdminState();
}

class _NotifikasiAdminState extends State<NotifikasiAdmin> {
  final Color biru = const Color(0xFF243592);

  String filterAktif = 'Semua';
  String? statusDipilih;

  final List<Map<String, dynamic>> daftarNotifikasi = [
    {
      'judul': 'Pengaduan Baru',
      'deskripsi':
          'Kerusakan kipas di ruang kelas XI RPL C',
      'tanggal': '19 November 2026',
      'waktu': '09.30 WIB',
      'status': 'Menunggu',
      'jenis': 'Baru',
      'icon': Icons.description_outlined,
      'baru': true,
    },
    {
      'judul': 'Pengaduan Diproses',
      'deskripsi': 'Lampu kelas XI TKJ A',
      'tanggal': '19 November 2026',
      'waktu': '08.15 WIB',
      'status': 'Diproses',
      'jenis': 'Status',
      'icon': Icons.assignment_outlined,
      'baru': false,
    },
    {
      'judul': 'Pengaduan Selesai',
      'deskripsi': 'Buku perpustakaan rusak',
      'tanggal': '18 November 2026',
      'waktu': '13.20 WIB',
      'status': 'Selesai',
      'jenis': 'Status',
      'icon': Icons.fact_check_outlined,
      'baru': false,
    },
  ];

  List<Map<String, dynamic>> get notifikasiTampil {
    if (filterAktif == 'Tugas Baru') {
      return daftarNotifikasi
          .where((data) => data['jenis'] == 'Baru')
          .toList();
    }

    if (filterAktif == 'Status' && statusDipilih != null) {
      return daftarNotifikasi
          .where((data) => data['status'] == statusDipilih)
          .toList();
    }

    return daftarNotifikasi;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Text(
                'Notifikasi',
                style: TextStyle(
                  color: biru,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 22),

              // FILTER
              Row(
                children: [
                  Expanded(
                    child: tombolFilter('Semua'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: tombolFilter('Tugas Baru'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: tombolStatus(),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // DAFTAR NOTIFIKASI
              Expanded(
                child: notifikasiTampil.isEmpty
                    ? const Center(
                        child: Text('Tidak ada notifikasi'),
                      )
                    : ListView.builder(
                        itemCount: notifikasiTampil.length,
                        itemBuilder: (context, index) {
                          return kartuNotifikasi(
                            notifikasiTampil[index],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: BottomNavAdmin(
        selectedIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const DaftarPengaduan(),
              ),
            );
          } else if (index == 2) {
            // Tetap di halaman Notifikasi
          } else if (index == 3) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Halaman Profil Admin belum tersedia'),
              ),
            );
          }
        },
      ),
    );
  }

  // TOMBOL FILTER BIASA
  Widget tombolFilter(String nama) {
    bool aktif = filterAktif == nama;

    return OutlinedButton(
      onPressed: () {
        setState(() {
          filterAktif = nama;
          statusDipilih = null;
        });
      },
      style: OutlinedButton.styleFrom(
        backgroundColor: aktif ? biru : Colors.white,
        foregroundColor: aktif ? Colors.white : biru,
        side: BorderSide(
          color: aktif ? biru : Colors.grey.shade300,
        ),
        padding: const EdgeInsets.symmetric(vertical: 11),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: FittedBox(
        child: Text(
          nama,
          style: const TextStyle(fontSize: 11),
        ),
      ),
    );
  }

  // DROPDOWN STATUS
  Widget tombolStatus() {
    return PopupMenuButton<String>(
      onSelected: (value) {
        setState(() {
          filterAktif = 'Status';
          statusDipilih = value;
        });
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'Menunggu',
          child: Text('Menunggu'),
        ),
        const PopupMenuItem(
          value: 'Diproses',
          child: Text('Diproses'),
        ),
        const PopupMenuItem(
          value: 'Selesai',
          child: Text('Selesai'),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 11,
          horizontal: 8,
        ),
        decoration: BoxDecoration(
          color: filterAktif == 'Status' ? biru : Colors.white,
          border: Border.all(
            color: filterAktif == 'Status'
                ? biru
                : Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                statusDipilih ?? 'Status',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: filterAktif == 'Status'
                      ? Colors.white
                      : biru,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: 3),
            Icon(
              Icons.keyboard_arrow_down,
              size: 17,
              color: filterAktif == 'Status'
                  ? Colors.white
                  : biru,
            ),
          ],
        ),
      ),
    );
  }

  // KARTU NOTIFIKASI
  Widget kartuNotifikasi(Map<String, dynamic> data) {
    return InkWell(
      onTap: () {
  if (data['jenis'] == 'Baru') {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailPenugasanAdmin(
          data: data,
        ),
      ),
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Halaman detail informasi pengaduan akan dibuat berikutnya',
        ),
      ),
    );
  }
},
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 13),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFB),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.grey.shade300,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              data['icon'],
              color: biru,
              size: 29,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['judul'],
                    style: TextStyle(
                      color: biru,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    data['deskripsi'],
                    style: const TextStyle(
                      color: Color(0xFF505050),
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 9),

                  Text(
                    '${data['tanggal']} • ${data['waktu']}',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),

            if (data['baru'] == true)
              const CircleAvatar(
                radius: 5,
                backgroundColor: Color(0xFFFFC107),
              )
            else
              Icon(
                Icons.chevron_right,
                color: biru,
              ),
          ],
        ),
      ),
    );
  }
}
