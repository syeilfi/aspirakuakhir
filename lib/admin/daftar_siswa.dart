import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'tambah_siswa.dart';

class DaftarSiswa extends StatefulWidget {
  const DaftarSiswa({super.key});

  @override
  State<DaftarSiswa> createState() => _DaftarSiswaState();
}

class _DaftarSiswaState extends State<DaftarSiswa> {
  final Color biru = const Color(0xFF243592);

  final TextEditingController pencarianController =
      TextEditingController();

  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> dataSiswa = [];

  bool sedangMemuat = true;
  bool sedangMengubahStatus = false;
  String? pesanError;

  // SORT
  static const Map<String, String> opsiUrutan = {
    'nama_az': 'Nama A-Z',
    'nama_za': 'Nama Z-A',
    'kelas': 'Kelas A-Z',
    'aktif': 'Aktif dulu',
    'nonaktif': 'Nonaktif dulu',
  };
  String urutan = 'nama_az';

  // PAGINATION
  static const int perHalaman = 10;
  int halamanAktif = 1;

  @override
  void initState() {
    super.initState();
    ambilDataSiswa();
  }

  @override
  void dispose() {
    pencarianController.dispose();
    super.dispose();
  }

  // MENGAMBIL DATA SISWA DARI SUPABASE
  Future<void> ambilDataSiswa() async {
    if (mounted) {
      setState(() {
        sedangMemuat = true;
        pesanError = null;
      });
    }

    try {
      final hasil = await supabase
          .from('siswa')
          .select('''
            id_siswa,
            id_akun,
            id_kelas,
            nama_siswa,
            nisn,
            email,
            foto_profil,
            kelas(
              nama_kelas,
              tingkat,
              jurusan(
                nama_jurusan
              )
            ),
            akun(
              username,
              status
            )
          ''')
          .order('nama_siswa');

      final List<Map<String, dynamic>> data = [];

      for (final item in hasil) {
        final kelas = item['kelas'];
        final akun = item['akun'];

        String kelasLengkap = '-';

        if (kelas is Map) {
          final tingkat = kelas['tingkat']?.toString() ?? '';
          final namaKelas =
              kelas['nama_kelas']?.toString() ?? '';

          final dataJurusan = kelas['jurusan'];

          final namaJurusan = dataJurusan is Map
              ? dataJurusan['nama_jurusan']?.toString() ?? ''
              : '';

          kelasLengkap =
              '$tingkat $namaJurusan $namaKelas'.trim();
        }

        // MENGAMBIL SIGNED URL FOTO PROFIL
        String? fotoUrl;
        final fotoPath = item['foto_profil']?.toString();

        if (fotoPath != null && fotoPath.isNotEmpty) {
          try {
            final hasilFoto = await supabase.storage
                .from('foto-profil')
                .createSignedUrl(fotoPath, 3600);

            fotoUrl = hasilFoto;
          } catch (e) {
            debugPrint('Gagal mengambil foto profil: $e');
          }
        }

        data.add({
          'id_siswa': item['id_siswa'],
          'id_akun': item['id_akun'],
          'id_kelas': item['id_kelas'],
          'nama': item['nama_siswa'] ?? '',
          'username': akun is Map
              ? akun['username'] ?? ''
              : '',
          'status': akun is Map
              ? akun['status'] ?? 'aktif'
              : 'aktif',
          'nisn': item['nisn'] ?? '',
          'kelas': kelasLengkap,
          'email': item['email'] ?? '',
          'foto_profil': fotoPath,
          'foto_url': fotoUrl,
        });
      }

      if (!mounted) return;

      setState(() {
        dataSiswa = data;
        sedangMemuat = false;
      });
    } catch (e) {
      debugPrint('ERROR AMBIL DATA SISWA: $e');

      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
        pesanError = e.toString();
      });
    }
  }

  // =======================================================
  // SEARCH + SORT
  // =======================================================

  // PENCARIAN: nama, NISN, kelas
  List<Map<String, dynamic>> get siswaTerfilter {
    final kataKunci =
        pencarianController.text.trim().toLowerCase();

    return dataSiswa.where((siswa) {
      return (siswa['nama'] ?? '')
              .toString()
              .toLowerCase()
              .contains(kataKunci) ||
          (siswa['nisn'] ?? '')
              .toString()
              .toLowerCase()
              .contains(kataKunci) ||
          (siswa['kelas'] ?? '')
              .toString()
              .toLowerCase()
              .contains(kataKunci);
    }).toList();
  }

  int _bandingNama(
    Map<String, dynamic> a,
    Map<String, dynamic> b,
  ) {
    return (a['nama'] ?? '')
        .toString()
        .toLowerCase()
        .compareTo((b['nama'] ?? '').toString().toLowerCase());
  }

  // HASIL PENCARIAN YANG SUDAH DIURUTKAN
  List<Map<String, dynamic>> get siswaTerurut {
    final list = siswaTerfilter;

    int urutStatus(Map<String, dynamic> s, String duluan) {
      return (s['status']?.toString() ?? 'aktif') == duluan
          ? 0
          : 1;
    }

    switch (urutan) {
      case 'nama_za':
        list.sort((a, b) => _bandingNama(b, a));
        break;
      case 'kelas':
        list.sort((a, b) {
          final k = (a['kelas'] ?? '')
              .toString()
              .toLowerCase()
              .compareTo(
                (b['kelas'] ?? '').toString().toLowerCase(),
              );
          return k != 0 ? k : _bandingNama(a, b);
        });
        break;
      case 'aktif':
        list.sort((a, b) {
          final s = urutStatus(a, 'aktif')
              .compareTo(urutStatus(b, 'aktif'));
          return s != 0 ? s : _bandingNama(a, b);
        });
        break;
      case 'nonaktif':
        list.sort((a, b) {
          final s = urutStatus(a, 'nonaktif')
              .compareTo(urutStatus(b, 'nonaktif'));
          return s != 0 ? s : _bandingNama(a, b);
        });
        break;
      default:
        list.sort(_bandingNama);
    }

    return list;
  }

  // TAMBAH SISWA
  Future<void> bukaTambahSiswa() async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const TambahSiswa(),
      ),
    );

    if (!mounted) return;

    if (hasil == true) {
      await ambilDataSiswa();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data siswa berhasil ditambahkan!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // EDIT SISWA
  Future<void> bukaEditSiswa(
    Map<String, dynamic> siswa,
  ) async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => TambahSiswa(
          dataSiswa: {
            'id_siswa': siswa['id_siswa'].toString(),
            'id_kelas': siswa['id_kelas'].toString(),
            'nama': siswa['nama'].toString(),
            'username': siswa['username'].toString(),
            'nisn': siswa['nisn'].toString(),
            'kelas': siswa['kelas'].toString(),
            'email': siswa['email'].toString(),
            'foto_profil':
                siswa['foto_profil']?.toString() ?? '',
          },
        ),
      ),
    );

    if (!mounted) return;

    if (hasil == true) {
      await ambilDataSiswa();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data siswa berhasil diperbarui!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // AKTIFKAN / NONAKTIFKAN SISWA
  Future<void> ubahStatusSiswa(
    Map<String, dynamic> siswa,
  ) async {
    if (sedangMengubahStatus) return;

    final statusSekarang =
        siswa['status']?.toString() ?? 'aktif';

    final statusBaru =
        statusSekarang == 'aktif' ? 'nonaktif' : 'aktif';

    final namaAksi =
        statusBaru == 'nonaktif'
            ? 'Nonaktifkan'
            : 'Aktifkan';

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            '$namaAksi Akun Siswa?',
            style: TextStyle(
              color: biru,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            statusBaru == 'nonaktif'
                ? 'Apakah kamu yakin ingin menonaktifkan akun '
                    '${siswa['nama']}?\n\n'
                    'Siswa tersebut tidak dapat login sampai '
                    'akunnya diaktifkan kembali.'
                : 'Apakah kamu yakin ingin mengaktifkan kembali '
                    'akun ${siswa['nama']}?\n\n'
                    'Siswa tersebut dapat login kembali.',
            style: const TextStyle(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text(
                'Batal',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: statusBaru == 'nonaktif'
                    ? Colors.red
                    : Colors.green,
                foregroundColor: Colors.white,
              ),
              child: Text('Ya, $namaAksi'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true || !mounted) return;

    setState(() {
      sedangMengubahStatus = true;
    });

    try {
      final hasil = await supabase.functions.invoke(
        'ubah-status-siswa',
        body: {
          'id_siswa': siswa['id_siswa'],
          'status': statusBaru,
        },
      );

      final data = hasil.data;

      if (data is Map && data['success'] == true) {
        await ambilDataSiswa();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              data['message']?.toString() ??
                  'Status akun berhasil diubah!',
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception(
          data is Map
              ? data['message']?.toString() ??
                  'Gagal mengubah status akun.'
              : 'Respons dari server tidak sesuai.',
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah status: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          sedangMengubahStatus = false;
        });
      }
    }
  }

  // FOTO PROFIL SISWA
  // HANYA MENAMPILKAN FOTO, TANPA TOMBOL KAMERA
  Widget fotoProfilSiswa(
    Map<String, dynamic> siswa,
  ) {
    final fotoUrl = siswa['foto_url']?.toString();

    return Container(
      width: 54,
      height: 54,
      decoration: const BoxDecoration(
        color: Color(0xFFE8EDF5),
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: fotoUrl != null && fotoUrl.isNotEmpty
            ? Image.network(
                fotoUrl,
                width: 54,
                height: 54,
                fit: BoxFit.cover,
                errorBuilder: (
                  context,
                  error,
                  stackTrace,
                ) {
                  return Icon(
                    Icons.person,
                    color: biru,
                    size: 32,
                  );
                },
              )
            : Icon(
                Icons.person,
                color: biru,
                size: 32,
              ),
      ),
    );
  }

  // KARTU SISWA
  Widget kartuSiswa(Map<String, dynamic> siswa) {
    final status =
        siswa['status']?.toString() ?? 'aktif';

    final isAktif = status == 'aktif';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x33C8DFDB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // FOTO PROFIL TANPA IKON KAMERA
          fotoProfilSiswa(siswa),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  siswa['nama'] ?? '',
                  style: TextStyle(
                    color: biru,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'NISN: ${siswa['nisn']}',
                  style: const TextStyle(
                    color: Color(0xFF505050),
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  'Kelas: ${siswa['kelas']}',
                  style: const TextStyle(
                    color: Color(0xFF505050),
                    fontSize: 11,
                  ),
                ),

                const SizedBox(height: 6),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isAktif
                        ? const Color(0xFFDDF4E2)
                        : const Color(0xFFFFE0E0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isAktif ? 'Aktif' : 'Nonaktif',
                    style: TextStyle(
                      color: isAktif
                          ? Colors.green.shade800
                          : Colors.red.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 5),

          Column(
            children: [
              // TOMBOL EDIT SISWA
              InkWell(
                onTap: sedangMengubahStatus
                    ? null
                    : () => bukaEditSiswa(siswa),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0x8066A3BF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.edit,
                    color: biru,
                    size: 20,
                  ),
                ),
              ),

              const SizedBox(height: 7),

              // TOMBOL AKTIF / NONAKTIF
              InkWell(
                onTap: sedangMengubahStatus
                    ? null
                    : () => ubahStatusSiswa(siswa),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: isAktif
                        ? const Color(0xFFFFE0E0)
                        : const Color(0xFFDDF4E2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: sedangMengubahStatus
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.blue,
                          ),
                        )
                      : Icon(
                          isAktif
                              ? Icons.person_off
                              : Icons.person_add_alt_1,
                          color: isAktif
                              ? Colors.red
                              : Colors.green,
                          size: 20,
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =======================================================
  // BARIS URUTAN (SORT)
  // =======================================================

  Widget barisUrutan(int total) {
    return Row(
      children: [
        Text(
          '$total siswa',
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF505050),
          ),
        ),
        const Spacer(),
        PopupMenuButton<String>(
          tooltip: 'Urutkan',
          onSelected: (value) {
            setState(() {
              urutan = value;
              halamanAktif = 1;
            });
          },
          itemBuilder: (context) {
            return opsiUrutan.entries.map((e) {
              return PopupMenuItem<String>(
                value: e.key,
                child: Text(e.value),
              );
            }).toList();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: const Color(0x33C8DFDB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sort, size: 16, color: biru),
                const SizedBox(width: 5),
                Text(
                  opsiUrutan[urutan] ?? 'Urutkan',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: biru,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // =======================================================
  // PAGINATION
  // =======================================================

  Widget barisPagination(int totalHalaman, int total) {
    if (total == 0 || totalHalaman <= 1) {
      return const SizedBox.shrink();
    }

    // tampilkan maksimal 5 nomor halaman
    final pertama = (halamanAktif - 2)
        .clamp(1, math.max(1, totalHalaman - 4))
        .toInt();
    final terakhir = math.min(totalHalaman, pertama + 4);

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: halamanAktif > 1
                ? () => setState(() => halamanAktif--)
                : null,
            icon: const Icon(Icons.chevron_left),
            color: biru,
          ),
          for (int p = pertama; p <= terakhir; p++)
            GestureDetector(
              onTap: () => setState(() => halamanAktif = p),
              child: Container(
                constraints: const BoxConstraints(minWidth: 28),
                height: 28,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p == halamanAktif
                      ? biru
                      : const Color(0x33C8DFDB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$p',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: p == halamanAktif ? Colors.white : biru,
                  ),
                ),
              ),
            ),
          IconButton(
            onPressed: halamanAktif < totalHalaman
                ? () => setState(() => halamanAktif++)
                : null,
            icon: const Icon(Icons.chevron_right),
            color: biru,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasilFilter = siswaTerurut;
    final total = hasilFilter.length;
    final totalHalaman =
        math.max(1, (total / perHalaman).ceil());

    if (halamanAktif > totalHalaman) {
      halamanAktif = totalHalaman;
    }

    final mulai = (halamanAktif - 1) * perHalaman;
    final selesai = math.min(total, mulai + perHalaman);
    final dataHalaman = total == 0
        ? <Map<String, dynamic>>[]
        : hasilFilter.sublist(mulai, selesai);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7F8),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: biru,
          ),
        ),
        title: Text(
          'Data Siswa',
          style: TextStyle(
            color: biru,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // SEARCH + TAMBAH
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 45,
                    decoration: BoxDecoration(
                      color: const Color(0x33C8DFDB),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: TextField(
                      controller: pencarianController,
                      onChanged: (value) {
                        setState(() {
                          halamanAktif = 1;
                        });
                      },
                      decoration: const InputDecoration(
                        hintText: 'Cari nama, NISN, atau kelas...',
                        hintStyle: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Color(0xFF243592),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 9),

                SizedBox(
                  height: 45,
                  child: ElevatedButton(
                    onPressed: bukaTambahSiswa,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0x8066A3BF),
                      foregroundColor: biru,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.add, size: 18),
                        SizedBox(width: 3),
                        Text(
                          'Tambah Siswa',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // SORT
            barisUrutan(total),

            const SizedBox(height: 12),

            Expanded(
              child: sedangMemuat
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : pesanError != null
                      ? Center(
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Gagal mengambil data siswa',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                pesanError!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 11,
                                ),
                              ),

                              const SizedBox(height: 12),

                              ElevatedButton(
                                onPressed: ambilDataSiswa,
                                child: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        )
                      : dataHalaman.isEmpty
                          ? const Center(
                              child: Text(
                                'Siswa tidak ditemukan',
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: ambilDataSiswa,
                              child: ListView.builder(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                itemCount: dataHalaman.length,
                                itemBuilder: (context, index) {
                                  return kartuSiswa(
                                    dataHalaman[index],
                                  );
                                },
                              ),
                            ),
            ),

            // PAGINATION
            if (!sedangMemuat && pesanError == null)
              barisPagination(totalHalaman, total),
          ],
        ),
      ),
    );
  }
}