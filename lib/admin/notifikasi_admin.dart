import 'package:flutter/material.dart';
import 'daftar_pengaduan.dart';
import 'detail_penugasan_admin.dart';
import 'detail_laporan_admin.dart';
import 'profil_admin.dart';
import 'dashboard_admin.dart';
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
      'deskripsi': 'Kerusakan kipas di ruang kelas XI RPL C',
      'tanggal': '19 November 2026',
      'waktu': '09.30 WIB',
      'status': 'Menunggu',
      'jenis': 'Baru',
      'icon': Icons.bookmark_border,
      'baru': true,
    },
    {
      'judul': 'Pengaduan Diproses',
      'deskripsi': 'Bully Kelas X-Tkj B',
      'tanggal': '19 November 2026',
      'waktu': '08.15 WIB',
      'status': 'Diproses',
      'jenis': 'Status',
      'icon': Icons.assignment_turned_in_outlined,
      'baru': false,
      'pengaduan': {
        'judul': 'Bully Kelas X-Tkj B',
        'kategori': 'Kesiswaan',
        'tanggal': '07 Oct 2026',
        'status': 'Proses',
      },
    },
    {
      'judul': 'Pengaduan Selesai',
      'deskripsi': 'Kursi Kelas XII-Rpl B Rusak',
      'tanggal': '18 November 2026',
      'waktu': '13.20 WIB',
      'status': 'Selesai',
      'jenis': 'Status',
      'icon': Icons.check_box_outlined,
      'baru': false,
      'pengaduan': {
        'judul': 'Kursi Kelas XII-Rpl B Rusak',
        'kategori': 'Fasilitas',
        'tanggal': '12 Sep 2026',
        'status': 'Selesai',
      },
    },
  ];

  // FILTER NOTIFIKASI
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
          padding: const EdgeInsets.fromLTRB(18, 38, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // JUDUL
              Text(
                'Notifikasi',
                style: TextStyle(
                  color: biru,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              // FILTER
              Row(
                children: [
                  Expanded(
                    child: tombolFilter('Semua'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: tombolFilter('Tugas Baru'),
                  ),
                  const SizedBox(width: 10),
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
                        child: Text(
                          'Tidak ada notifikasi',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.zero,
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
            // Tetap di halaman Notifikasi
          } else if (index == 3) {
            Navigator.pushReplacement(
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

  // FILTER KAPSUL
  Widget tombolFilter(String nama) {
    bool aktif = filterAktif == nama;

    return SizedBox(
      height: 27,
      child: OutlinedButton(
        onPressed: () {
          setState(() {
            filterAktif = nama;
            statusDipilih = null;
          });
        },
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          backgroundColor:
              aktif ? const Color(0xFF7299B8) : const Color(0xFFF5F8F8),
          foregroundColor: aktif ? Colors.white : const Color(0xFF8AA8A8),
          side: BorderSide(
            color: aktif
                ? const Color(0xFF7299B8)
                : const Color(0xFFD5E0E0),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: FittedBox(
          child: Text(
            nama,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  // FILTER STATUS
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
        height: 27,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 7),
        decoration: BoxDecoration(
          color: filterAktif == 'Status'
              ? const Color(0xFF7299B8)
              : const Color(0xFFF5F8F8),
          border: Border.all(
            color: filterAktif == 'Status'
                ? const Color(0xFF7299B8)
                : const Color(0xFFD5E0E0),
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          statusDipilih ?? 'Status',
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: filterAktif == 'Status'
                ? Colors.white
                : const Color(0xFF8AA8A8),
            fontSize: 10,
          ),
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
          // Diproses / Selesai -> halaman Detail Pengaduan
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailLaporanAdmin(
                data: data['pengaduan'] as Map<String, dynamic>,
              ),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(
          horizontal: 9,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F8F8),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFFD5DEDE),
            width: 0.8,
          ),
        ),
        child: Row(
          children: [
            // IKON
            Container(
              width: 29,
              height: 29,
              decoration: BoxDecoration(
                color: const Color(0xFFE0EDF3),
                border: Border.all(
                  color: const Color(0xFFB8D0DD),
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(
                data['icon'] as IconData,
                color: const Color(0xFF386A9C),
                size: 19,
              ),
            ),

            const SizedBox(width: 9),

            // INFORMASI NOTIFIKASI
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['judul'],
                    style: const TextStyle(
                      color: Color(0xFF294B82),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    data['deskripsi'],
                    style: const TextStyle(
                      color: Color(0xFF505050),
                      fontSize: 9,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 3),

                  Text(
                    '${data['tanggal']} • ${data['waktu']}',
                    style: const TextStyle(
                      color: Color(0xFF666666),
                      fontSize: 8,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 5),

            // PENANDA NOTIFIKASI
            if (data['baru'] == true)
              const Padding(
                padding: EdgeInsets.only(bottom: 19, right: 2),
                child: CircleAvatar(
                  radius: 3.5,
                  backgroundColor: Color(0xFFE5B93E),
                ),
              )
            else
              const Icon(
                Icons.chevron_right,
                color: Color(0xFF777777),
                size: 19,
              ),
          ],
        ),
      ),
    );
  }
}