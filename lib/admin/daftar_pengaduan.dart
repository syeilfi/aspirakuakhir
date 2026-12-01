
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'dashboard_admin.dart';
import 'notifikasi_admin.dart';
import 'profil_admin.dart';
import 'detail_laporan_admin.dart';

class DaftarPengaduan extends StatefulWidget {
  final String filterAwal;
  final String? filterKategori;

  const DaftarPengaduan({
    super.key,
    this.filterAwal = 'Semua',
    this.filterKategori,
  });

  @override
  State<DaftarPengaduan> createState() => _DaftarPengaduanState();
}

class _DaftarPengaduanState extends State<DaftarPengaduan> {
  final Color biru = const Color(0xFF293B95);
  final Color biruMuda = const Color(0xFF65A9C3);

  final supabase = Supabase.instance.client;

  late String filterAktif;

  String pencarian = '';
  int halamanAktif = 1;

  bool sedangMemuat = true;
  String? pesanError;

  List<Map<String, dynamic>> semuaData = [];

  @override
  void initState() {
    super.initState();
    filterAktif = widget.filterAwal;
    ambilDataPengaduan();
  }

  // MENGAMBIL DATA RELASI
  Map<String, dynamic>? ambilRelasi(dynamic relasi) {
    if (relasi is Map) {
      return Map<String, dynamic>.from(relasi);
    }

    if (relasi is List &&
        relasi.isNotEmpty &&
        relasi.first is Map) {
      return Map<String, dynamic>.from(relasi.first);
    }

    return null;
  }

  // MENGAMBIL DATA PENGADUAN DARI SUPABASE
  Future<void> ambilDataPengaduan() async {
    if (!mounted) return;

    setState(() {
      sedangMemuat = true;
      pesanError = null;
    });

    try {
      // 1. AMBIL ID PENGADUAN YANG SUDAH DITUGASKAN
      final responsePenugasan = await supabase
          .from('penugasan')
          .select('id_pengaduan');

      final Set<String> idSudahDitugaskan =
          responsePenugasan
              .map((item) => item['id_pengaduan'].toString())
              .toSet();

      // 2. AMBIL DATA PENGADUAN DARI SUPABASE
      final response = await supabase
    .from('pengaduan')
    .select('''
      id_pengaduan,
      id_siswa,
      id_kategori,
      judul,
      tanggal_pengaduan,
      status_saat_ini,
      lokasi,
      deskripsi,
      foto_bukti,
      bukti_path,
      is_anonim,
      identitas_admin_terbuka,
      kategori (
        nama_kategori
      ),
      siswa (
        nama_siswa
      )
    ''')
    .order(
      'tanggal_pengaduan',
      ascending: false,
    );

      final List<Map<String, dynamic>> hasil = [];

      for (final item in response) {
        // 3. CEK APAKAH PENGADUAN SUDAH DITUGASKAN
        final idPengaduan =
            item['id_pengaduan'].toString();

        if (!idSudahDitugaskan.contains(idPengaduan)) {
          continue;
        }

        // 4. AMBIL DATA RELASI KATEGORI DAN SISWA
        final kategoriMap = ambilRelasi(item['kategori']);
        final siswaMap = ambilRelasi(item['siswa']);

        final String namaKategori =
            kategoriMap?['nama_kategori']?.toString().trim() ??
                'Lainnya';

        final String namaSiswa =
            siswaMap?['nama_siswa']?.toString() ?? '-';

        // 5. FILTER KATEGORI LANGSUNG DARI DASHBOARD
        // Jika Dashboard memilih Humas, maka hanya Humas
        // yang boleh masuk ke daftar.
        if (widget.filterKategori != null &&
            namaKategori.toLowerCase() !=
                widget.filterKategori!.trim().toLowerCase()) {
          continue;
        }

        // 6. KONVERSI STATUS DARI DATABASE
        final String statusDatabase =
            (item['status_saat_ini'] ?? '')
                .toString()
                .trim()
                .toLowerCase();

        String statusTampilan;

        if (statusDatabase == 'menunggu') {
          statusTampilan = 'Menunggu';
        } else if (statusDatabase == 'proses' ||
            statusDatabase == 'diproses') {
          statusTampilan = 'Proses';
        } else if (statusDatabase == 'selesai') {
          statusTampilan = 'Selesai';
        } else {
          statusTampilan =
              item['status_saat_ini']?.toString() ?? '-';
        }

        // 7. AMBIL JUDUL PENGADUAN
        final String judul =
            (item['judul'] ?? 'Pengaduan tanpa judul')
                .toString();

        // 8. FORMAT TANGGAL
        final String tanggal =
            formatTanggal(item['tanggal_pengaduan']);

        // 9. AMBIL PATH FOTO
        final String fotoSiswa =
            item['foto_bukti']?.toString().trim() ?? '';

        final String fotoBuktiPetugas =
            item['bukti_path']?.toString().trim() ?? '';

        debugPrint('===== DATA PENGADUAN ADMIN =====');
        debugPrint('ID PENGADUAN: $idPengaduan');
        debugPrint('NAMA SISWA: $namaSiswa');
        debugPrint('KATEGORI: $namaKategori');
        debugPrint('FOTO SISWA: $fotoSiswa');
        debugPrint('FOTO PETUGAS: $fotoBuktiPetugas');
        debugPrint('STATUS: $statusTampilan');

        // 10. MASUKKAN DATA KE DAFTAR
        hasil.add({
  ...Map<String, dynamic>.from(item),

  'judul': judul,
  'kategori': namaKategori,
  'tanggal': tanggal,
  'status': statusTampilan,

  // DATA IDENTITAS SISWA
  'nama_siswa': namaSiswa,
  'is_anonim': item['is_anonim'] == true,
  'identitas_admin_terbuka':
      item['identitas_admin_terbuka'] == true,

  'icon': iconKategori(namaKategori),

  // FOTO ASLI DARI SISWA
  'foto': fotoSiswa,

  // FOTO BUKTI PENANGANAN DARI PETUGAS
  'fotoBuktiPetugas': fotoBuktiPetugas,
});
      }

      if (!mounted) return;

      setState(() {
        semuaData = hasil;
        sedangMemuat = false;
        halamanAktif = 1;
      });

      debugPrint(
        'Jumlah pengaduan yang sudah ditugaskan dan sesuai filter: ${hasil.length}',
      );
    } catch (e) {
      debugPrint('Gagal mengambil pengaduan: $e');

      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
        pesanError = e.toString();
      });
    }
  }

  // FORMAT TANGGAL
  String formatTanggal(dynamic tanggalDatabase) {
    if (tanggalDatabase == null) {
      return '-';
    }

    final tanggal = DateTime.tryParse(
      tanggalDatabase.toString(),
    );

    if (tanggal == null) {
      return tanggalDatabase.toString();
    }

    const namaBulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return '${tanggal.day.toString().padLeft(2, '0')} '
        '${namaBulan[tanggal.month - 1]} '
        '${tanggal.year}';
  }

  // ICON BERDASARKAN KATEGORI
  IconData iconKategori(String kategori) {
    final nama = kategori.toLowerCase();

    if (nama.contains('fasilitas')) {
      return Icons.chair;
    } else if (nama.contains('kurikulum')) {
      return Icons.calendar_month;
    } else if (nama.contains('humas')) {
      return Icons.campaign;
    } else if (nama.contains('kesiswaan')) {
      return Icons.person;
    } else if (nama.contains('keamanan')) {
      return Icons.security;
    }

    return Icons.assignment;
  }

  // DATA YANG SUDAH DIFILTER
  List<Map<String, dynamic>> get dataTerfilter {
    return semuaData.where((data) {
      // FILTER STATUS
      final cocokStatus =
          filterAktif == 'Semua' ||
          data['status'] == filterAktif;

      // FILTER KATEGORI
      final cocokKategori =
          widget.filterKategori == null ||
          data['kategori'].toString().trim().toLowerCase() ==
              widget.filterKategori!.trim().toLowerCase();

      // FILTER PENCARIAN
      final kataCari = pencarian.toLowerCase();

      final cocokCari =
          data['judul']
              .toString()
              .toLowerCase()
              .contains(kataCari) ||
          data['kategori']
              .toString()
              .toLowerCase()
              .contains(kataCari) ||
          data['nama_siswa']
              .toString()
              .toLowerCase()
              .contains(kataCari);

      return cocokStatus && cocokKategori && cocokCari;
    }).toList();
  }

  // JUMLAH HALAMAN
  int get jumlahHalaman {
    return (dataTerfilter.length / 10).ceil();
  }

  // DATA SESUAI HALAMAN AKTIF
  List<Map<String, dynamic>> get dataHalaman {
    final mulai = (halamanAktif - 1) * 10;
    final selesai =
        (mulai + 10).clamp(0, dataTerfilter.length);

    if (mulai >= dataTerfilter.length) {
      return [];
    }

    return dataTerfilter.sublist(mulai, selesai);
  }

  // WARNA STATUS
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

  // PILIH FILTER STATUS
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
        actions: [
          IconButton(
            onPressed: ambilDataPengaduan,
            icon: Icon(
              Icons.refresh,
              color: biru,
            ),
            tooltip: 'Muat ulang',
          ),
        ],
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
                        prefixIconConstraints:
                            const BoxConstraints(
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
                  onSelected: pilihStatus,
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F7F7),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: const Color(0xFFD6DEDE),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.filter_alt_outlined,
                          size: 13,
                        ),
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
                tombolStatus(
                  'Menunggu',
                  const Color(0xFF91C2D2),
                ),
                tombolStatus(
                  'Selesai',
                  const Color(0xFF42D65C),
                ),
                tombolStatus(
                  'Proses',
                  const Color(0xFFE8B443),
                ),
              ],
            ),
          ),

          const SizedBox(height: 5),

          // DAFTAR KARTU
          Expanded(
            child: sedangMemuat
                ? Center(
                    child: CircularProgressIndicator(
                      color: biru,
                    ),
                  )
                : pesanError != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                                size: 35,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Gagal mengambil data pengaduan',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: biru,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                pesanError!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 10,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ElevatedButton(
                                onPressed: ambilDataPengaduan,
                                child: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : data.isEmpty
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
                            padding: const EdgeInsets.fromLTRB(
                              12,
                              2,
                              12,
                              5,
                            ),
                            itemCount: dataHalaman.length,
                            itemBuilder: (context, index) {
                              return kartuPengaduan(
                                dataHalaman[index],
                              );
                            },
                          ),
          ),

          // PAGINATION
          if (!sedangMemuat && jumlahHalaman > 1)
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
                        margin: const EdgeInsets.symmetric(
                          horizontal: 2,
                        ),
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
            ikonNavbar(Icons.home, false, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const DashboardAdmin(),
                ),
              );
            }),
            ikonNavbar(
              Icons.assignment_turned_in,
              true,
              () {},
            ),
            ikonNavbar(Icons.notifications, false, () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotifikasiAdmin(),
                ),
              );
            }),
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
                data['icon'] as IconData,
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
                    data['judul']?.toString() ?? '-',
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
                    data['kategori']?.toString() ?? '-',
                    style: const TextStyle(
                      fontSize: 8,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    data['tanggal']?.toString() ?? '-',
                    style: const TextStyle(
                      fontSize: 7,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: warnaStatus(
                  data['status']?.toString() ?? '',
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                data['status']?.toString() ?? '-',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 7,
                  fontWeight: FontWeight.bold,
                ),
              ),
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
