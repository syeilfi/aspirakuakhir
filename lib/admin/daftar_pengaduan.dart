
import 'package:flutter/material.dart';
import 'dashboard_admin.dart';
import 'notifikasi_admin.dart';
import 'profil_admin.dart';
import 'detail_penugasan_admin.dart';
import 'detail_laporan_admin.dart';

class DaftarPengaduan extends StatefulWidget {
  final String filterAwal;

  const DaftarPengaduan({
    super.key,
    this.filterAwal = 'Semua',
  });

  @override
  State<DaftarPengaduan> createState() => _DaftarPengaduanState();
}

class _DaftarPengaduanState extends State<DaftarPengaduan> {
  final Color biru = const Color(0xFF293B95);
  final Color biruMuda = const Color(0xFF65A9C3);

  late String filterAktif;

  String pencarian = '';
  int halamanAktif = 1;

  final List<Map<String, dynamic>> semuaData = [
    {
      'judul': 'Kipas Kelas XI-Tkj B Rusak',
      'kategori': 'Fasilitas',
      'tanggal': '25 Sep 2026',
      'status': 'Menunggu',
      'icon': Icons.toys,
    },
    {
      'judul': 'Informasi jadwal ujian belum jelas',
      'kategori': 'Kurikulum',
      'tanggal': '07 Oct 2026',
      'status': 'Menunggu',
      'icon': Icons.calendar_month,
    },
    {
      'judul': 'Kipas Kelas XI-Tkj B Rusak',
      'kategori': 'Fasilitas',
      'tanggal': '25 Sep 2026',
      'status': 'Menunggu',
      'icon': Icons.toys,
    },
    {
      'judul': 'Informasi jadwal ujian belum jelas',
      'kategori': 'Kurikulum',
      'tanggal': '07 Oct 2026',
      'status': 'Menunggu',
      'icon': Icons.calendar_month,
    },
    {
      'judul': 'Kursi Kelas XII-Rpl B Rusak',
      'kategori': 'Fasilitas',
      'tanggal': '12 Sep 2026',
      'status': 'Selesai',
      'icon': Icons.chair,
    },
    {
      'judul': 'Tong Sampah Penuh di Depan Kelas XI-Metro B',
      'kategori': 'Kebersihan',
      'tanggal': '07 Oct 2026',
      'status': 'Selesai',
      'icon': Icons.cleaning_services,
    },
    {
      'judul': 'Kursi Kelas XII-Rpl B Rusak',
      'kategori': 'Fasilitas',
      'tanggal': '12 Sep 2026',
      'status': 'Selesai',
      'icon': Icons.chair,
    },
    {
      'judul': 'Tong Sampah Penuh di Depan Kelas XI-Metro B',
      'kategori': 'Kebersihan',
      'tanggal': '07 Oct 2026',
      'status': 'Selesai',
      'icon': Icons.cleaning_services,
    },
    {
      'judul': 'Bully Kelas X-Tkj B',
      'kategori': 'Kesiswaan',
      'tanggal': '07 Oct 2026',
      'status': 'Proses',
      'icon': Icons.person,
    },
    {
      'judul': 'Bully Kelas X-Tkj B',
      'kategori': 'Kesiswaan',
      'tanggal': '07 Oct 2026',
      'status': 'Proses',
      'icon': Icons.person,
    },
    {
      'judul': 'Bully Kelas X-Tkj B',
      'kategori': 'Kesiswaan',
      'tanggal': '07 Oct 2026',
      'status': 'Proses',
      'icon': Icons.person,
    },
    {
      'judul': 'Bully Kelas X-Tkj B',
      'kategori': 'Kesiswaan',
      'tanggal': '07 Oct 2026',
      'status': 'Proses',
      'icon': Icons.person,
    },
  ];

  @override
  void initState() {
    super.initState();
    filterAktif = widget.filterAwal;
  }

  List<Map<String, dynamic>> get dataTerfilter {
    return semuaData.where((data) {
      final cocokStatus = filterAktif == 'Semua' ||
          data['status'] == filterAktif;

      final cocokCari =
          data['judul'].toString().toLowerCase().contains(
                pencarian.toLowerCase(),
              ) ||
          data['kategori'].toString().toLowerCase().contains(
                pencarian.toLowerCase(),
              );

      return cocokStatus && cocokCari;
    }).toList();
  }
  // MAKSIMAL 10 PENGADUAN PER HALAMAN
int get jumlahHalaman {
  return (dataTerfilter.length / 10).ceil();
}

// DATA SESUAI HALAMAN AKTIF
List<Map<String, dynamic>> get dataHalaman {
  int mulai = (halamanAktif - 1) * 10;

  int selesai = mulai + 10;

  if (selesai > dataTerfilter.length) {
    selesai = dataTerfilter.length;
  }

  if (mulai >= dataTerfilter.length) {
    return [];
  }

  return dataTerfilter.sublist(mulai, selesai);
}

  Color warnaStatus(String status) {
    switch (status) {
      case 'Menunggu':
        return const Color(0xFF91C2D2);
      case 'Selesai':
        return const Color(0xFF42D65C);
      default:
        return const Color(0xFFE8B443);
    }
  }

  void pilihStatus(String status) {
    setState(() {
      filterAktif = status;
      halamanAktif = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = dataTerfilter;

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: biru,
            size: 21,
          ),
        ),
        title: Text(
          'Daftar Pengaduan',
          style: TextStyle(
            color: biru,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        centerTitle: true,
      ),

      body: Column(
        children: [
          // PENCARIAN DAN FILTER
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 33,
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          pencarian = value;
                          halamanAktif = 1;
                        });
                      },
                      style: const TextStyle(fontSize: 10),
                      decoration: InputDecoration(
                        hintText: 'Cari nama / judul laporan',
                        hintStyle: const TextStyle(fontSize: 9),
                        prefixIcon: const Icon(
                          Icons.search,
                          size: 14,
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 30,
                        ),
                        contentPadding: EdgeInsets.zero,
                        filled: true,
                        fillColor: const Color(0xFFF4F7F7),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(7),
                          borderSide: const BorderSide(
                            color: Color(0xFFD6DEDE),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(7),
                          borderSide: const BorderSide(
                            color: Color(0xFFD6DEDE),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 7),

                PopupMenuButton<String>(
                  tooltip: 'Filter',
                  onSelected: (value) => pilihStatus(value),
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'Semua',
                      child: Text('Semua'),
                    ),
                    PopupMenuItem(
                      value: 'Menunggu',
                      child: Text('Menunggu'),
                    ),
                    PopupMenuItem(
                      value: 'Selesai',
                      child: Text('Selesai'),
                    ),
                    PopupMenuItem(
                      value: 'Proses',
                      child: Text('Proses'),
                    ),
                  ],
                  child: Container(
                    height: 33,
                    padding: const EdgeInsets.symmetric(horizontal: 9),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F7F7),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: const Color(0xFFD6DEDE),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.filter_alt_outlined, size: 13),
                        SizedBox(width: 3),
                        Text(
                          'Filter',
                          style: TextStyle(fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // TOMBOL STATUS
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 5,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                tombolStatus('Menunggu', const Color(0xFF91C2D2)),
                tombolStatus('Selesai', const Color(0xFF42D65C)),
                tombolStatus('Proses', const Color(0xFFE8B443)),
              ],
            ),
          ),

          const SizedBox(height: 5),

          // DAFTAR KARTU
          Expanded(
            child: data.isEmpty
                ? Center(
                    child: Text(
                      'Belum ada pengaduan',
                      style: TextStyle(
                        color: biru,
                        fontSize: 13,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 2, 12, 5),
                    itemCount: dataHalaman.length,
                    itemBuilder: (context, index) {
                      return kartuPengaduan(dataHalaman[index]);
                    },
                  ),
          ),

          // PAGINATION
          // PAGINATION
if (jumlahHalaman > 1)
  Container(
    height: 43,
    decoration: const BoxDecoration(
      border: Border(
        top: BorderSide(
          color: Color(0xFFE5E5E5),
        ),
      ),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: halamanAktif > 1
              ? () {
                  setState(() {
                    halamanAktif--;
                  });
                }
              : null,
          icon: Icon(
            Icons.arrow_back,
            size: 15,
            color: biruMuda,
          ),
        ),

        for (int i = 1; i <= jumlahHalaman; i++)
          GestureDetector(
            onTap: () {
              setState(() {
                halamanAktif = i;
              });
            },
            child: Container(
              width: 21,
              height: 21,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: halamanAktif == i
                    ? const Color(0xFF7299C0)
                    : const Color(0xFFF2F0EA),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '$i',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: halamanAktif == i
                      ? Colors.white
                      : Colors.black54,
                ),
              ),
            ),
          ),

        IconButton(
          onPressed: halamanAktif < jumlahHalaman
              ? () {
                  setState(() {
                    halamanAktif++;
                  });
                }
              : null,
          icon: Icon(
            Icons.arrow_forward,
            size: 15,
            color: biruMuda,
          ),
        ),
      ],
    ),
  ),
        ],
      ),

      // BOTTOM NAVIGATION
bottomNavigationBar: Container(
  height: 57,
  decoration: const BoxDecoration(
    color: Colors.white,
    boxShadow: [
      BoxShadow(
        color: Colors.black12,
        blurRadius: 3,
      ),
    ],
  ),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceAround,
    children: [
      // HOME
      ikonNavbar(Icons.home, false, () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const DashboardAdmin(),
          ),
        );
      }),

      // DAFTAR PENGADUAN
      ikonNavbar(Icons.assignment_turned_in, true, () {}),

      // NOTIFIKASI
      ikonNavbar(Icons.notifications, false, () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const NotifikasiAdmin(),
          ),
        );
      }),

      // PROFIL
      ikonNavbar(Icons.account_circle, false, () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const ProfilAdmin(),
          ),
        );
      }),
    ],
  ),
),
    );
  }

  // TOMBOL STATUS
  Widget tombolStatus(String status, Color warna) {
    return GestureDetector(
      onTap: () => pilihStatus(
        filterAktif == status ? 'Semua' : status,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 11,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: warna,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: filterAktif == status
                ? biru
                : Colors.transparent,
            width: 1,
          ),
        ),
        child: Text(
          status,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // KARTU PENGADUAN
  Widget kartuPengaduan(Map<String, dynamic> data) {
    return GestureDetector(
      onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => DetailLaporanAdmin(
        data: data,
      ),
    ),
  );
},
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.symmetric(
          horizontal: 7,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F7F7),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: const Color(0xFFD7E0E0),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: const Color(0xFFB7D9E3),
              child: Icon(
                data['icon'],
                size: 17,
                color: biru,
              ),
            ),

            const SizedBox(width: 7),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['judul'],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: biru,
                      fontWeight: FontWeight.bold,
                      fontSize: 9,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    data['kategori'],
                    style: const TextStyle(
                      fontSize: 8,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    data['tanggal'],
                    style: const TextStyle(
                      fontSize: 7,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 4),

            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: warnaStatus(data['status']),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    data['status'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 7,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(width: 5),

            Icon(
              Icons.chevron_right,
              color: biruMuda,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  // NAVBAR
  Widget ikonNavbar(
    IconData icon,
    bool aktif,
    VoidCallback aksi,
  ) {
    return IconButton(
      onPressed: aksi,
      icon: Icon(
        icon,
        color: aktif ? biru : biruMuda,
        size: 23,
      ),
    );
  }
}
