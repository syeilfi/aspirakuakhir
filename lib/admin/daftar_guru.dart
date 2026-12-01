import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'tambah_guru.dart';

class DaftarGuru extends StatefulWidget {
  const DaftarGuru({super.key});

  @override
  State<DaftarGuru> createState() => _DaftarGuruState();
}

class _DaftarGuruState extends State<DaftarGuru> {
  final Color biru = const Color(0xFF243592);
  final TextEditingController pencarianController =
      TextEditingController();

  final supabase = Supabase.instance.client;

  List<Map<String, String>> dataGuru = [];

  bool sedangMemuat = true;
  bool sedangMengubahStatus = false;

  String? pesanError;

  // SORT
  static const Map<String, String> opsiUrutan = {
    'nama_az': 'Nama A-Z',
    'nama_za': 'Nama Z-A',
    'kategori': 'Kategori A-Z',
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
    ambilDataGuru();
  }

  @override
  void dispose() {
    pencarianController.dispose();
    super.dispose();
  }

  // MENGAMBIL DATA GURU
  Future<void> ambilDataGuru() async {
    if (mounted) {
      setState(() {
        sedangMemuat = true;
        pesanError = null;
      });
    }

    try {
      final hasil = await supabase
          .from('petugas')
          .select(
            'id_petugas, id_akun, nama_petugas, nip, jabatan, email, foto_profil',
          )
          .order('nama_petugas');

      final idsAkun = hasil
          .map((guru) => guru['id_akun'])
          .where((id) => id != null)
          .toList();

      final Map<String, String> usernameAkun = {};
      final Map<String, String> statusAkun = {};

      if (idsAkun.isNotEmpty) {
        final hasilAkun = await supabase
            .from('akun')
            .select('id_akun, username, status')
            .inFilter('id_akun', idsAkun);

        for (final akun in hasilAkun) {
          final idAkun = akun['id_akun'].toString();

          usernameAkun[idAkun] =
              akun['username']?.toString() ?? '';

          statusAkun[idAkun] =
              akun['status']?.toString() ?? 'aktif';
        }
      }

      final List<Map<String, String>> data = [];

      for (final guru in hasil) {
        final idAkun = guru['id_akun'].toString();
        final pathFoto = guru['foto_profil']?.toString();

        String urlFoto = '';

        if (pathFoto != null && pathFoto.trim().isNotEmpty) {
          try {
            urlFoto = await supabase.storage
                .from('foto-profil')
                .createSignedUrl(pathFoto, 3600);
          } catch (e) {
            debugPrint(
              'Gagal mengambil foto ${guru['nama_petugas']}: $e',
            );
          }
        }

        data.add({
          'id_petugas': guru['id_petugas'].toString(),
          'id_akun': idAkun,
          'nama': guru['nama_petugas']?.toString() ?? '',
          'nip': guru['nip']?.toString() ?? '',
          'kategori': guru['jabatan']?.toString() ?? '',
          'email': guru['email']?.toString() ?? '',
          'username': usernameAkun[idAkun] ?? '',
          'status': statusAkun[idAkun] ?? 'aktif',
          'foto_profil': pathFoto ?? '',
          'url_foto': urlFoto,
        });
      }

      if (!mounted) return;

      setState(() {
        dataGuru = data;
        sedangMemuat = false;
      });
    } catch (e) {
      debugPrint('ERROR AMBIL DATA GURU: $e');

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

  // PENCARIAN: nama, NIP, kategori
  List<Map<String, String>> get guruTerfilter {
    final kataKunci =
        pencarianController.text.trim().toLowerCase();

    return dataGuru.where((guru) {
      return (guru['nama'] ?? '').toLowerCase().contains(kataKunci) ||
          (guru['nip'] ?? '').toLowerCase().contains(kataKunci) ||
          (guru['kategori'] ?? '').toLowerCase().contains(kataKunci);
    }).toList();
  }

  int _bandingNama(
    Map<String, String> a,
    Map<String, String> b,
  ) {
    return (a['nama'] ?? '')
        .toLowerCase()
        .compareTo((b['nama'] ?? '').toLowerCase());
  }

  // HASIL PENCARIAN YANG SUDAH DIURUTKAN
  List<Map<String, String>> get guruTerurut {
    final list = guruTerfilter;

    int urutStatus(Map<String, String> g, String duluan) {
      return (g['status'] ?? 'aktif') == duluan ? 0 : 1;
    }

    switch (urutan) {
      case 'nama_za':
        list.sort((a, b) => _bandingNama(b, a));
        break;
      case 'kategori':
        list.sort((a, b) {
          final k = (a['kategori'] ?? '')
              .toLowerCase()
              .compareTo((b['kategori'] ?? '').toLowerCase());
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

  // TAMBAH GURU
  Future<void> bukaTambahGuru() async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const TambahGuru(),
      ),
    );

    if (!mounted) return;

    if (hasil == true) {
      await ambilDataGuru();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data guru berhasil ditambahkan!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // EDIT GURU
  Future<void> bukaEditGuru(Map<String, String> guru) async {
    final hasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => TambahGuru(dataGuru: guru),
      ),
    );

    if (!mounted) return;

    if (hasil == true) {
      await ambilDataGuru();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data guru berhasil diperbarui!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  // AKTIFKAN / NONAKTIFKAN GURU
  Future<void> ubahStatusGuru(Map<String, String> guru) async {
    if (sedangMengubahStatus) return;

    final statusSekarang = guru['status'] ?? 'aktif';
    final statusBaru =
        statusSekarang == 'aktif' ? 'nonaktif' : 'aktif';

    final namaGuru = guru['nama'] ?? 'Guru';

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) {
        final nonaktifkan = statusBaru == 'nonaktif';

        return AlertDialog(
          title: Text(
            nonaktifkan
                ? 'Nonaktifkan Akun Guru?'
                : 'Aktifkan Akun Guru?',
          ),
          content: Text(
            nonaktifkan
                ? 'Apakah kamu yakin ingin menonaktifkan akun $namaGuru?'
                : 'Apakah kamu yakin ingin mengaktifkan kembali akun $namaGuru?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    nonaktifkan ? Colors.red : Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                nonaktifkan ? 'Ya, Nonaktifkan' : 'Ya, Aktifkan',
              ),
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
      final idPetugas = guru['id_petugas'];

      if (idPetugas == null || idPetugas.isEmpty) {
        throw Exception('ID guru tidak ditemukan.');
      }

      final hasil = await supabase.functions.invoke(
        'ubah-status-petugas',
        body: {
          'id_petugas': int.parse(idPetugas),
          'status': statusBaru,
        },
      );

      if (hasil.data is! Map || hasil.data['success'] != true) {
        final pesan = hasil.data is Map
            ? hasil.data['message']?.toString() ??
                'Gagal mengubah status guru.'
            : 'Gagal mengubah status guru.';

        throw Exception(pesan);
      }

      await ambilDataGuru();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            statusBaru == 'aktif'
                ? 'Akun guru berhasil diaktifkan!'
                : 'Akun guru berhasil dinonaktifkan!',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      debugPrint('ERROR UBAH STATUS GURU: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah status guru: $e'),
          backgroundColor: Colors.red,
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

  // FOTO GURU
  Widget fotoGuru(Map<String, String> guru) {
    final urlFoto = guru['url_foto'] ?? '';

    return Container(
      width: 54,
      height: 54,
      decoration: const BoxDecoration(
        color: Color(0xFFE8EDF5),
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: urlFoto.isNotEmpty
            ? Image.network(
                urlFoto,
                width: 54,
                height: 54,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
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

  // KARTU GURU
  Widget kartuGuru(Map<String, String> guru) {
    final aktif = guru['status'] == 'aktif';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x33C8DFDB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // FOTO PROFIL GURU
          fotoGuru(guru),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  guru['nama'] ?? '',
                  style: TextStyle(
                    color: biru,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'NIP: ${guru['nip']}',
                  style: const TextStyle(
                    color: Color(0xFF505050),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Kategori: ${guru['kategori']}',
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
                    color: aktif
                        ? const Color(0xFFDDF3E2)
                        : const Color(0xFFFFE0E0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    aktif ? 'Aktif' : 'Nonaktif',
                    style: TextStyle(
                      color: aktif
                          ? Colors.green.shade800
                          : Colors.red.shade700,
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
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: sedangMengubahStatus
                    ? null
                    : () => bukaEditGuru(guru),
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

              InkWell(
                onTap: sedangMengubahStatus
                    ? null
                    : () => ubahStatusGuru(guru),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: aktif
                        ? const Color(0xFFFFE0E0)
                        : const Color(0xFFDDF3E2),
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
                          aktif
                              ? Icons.person_off
                              : Icons.person_add_alt_1,
                          color: aktif ? Colors.red : Colors.green,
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
          '$total guru',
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
    final hasilFilter = guruTerurut;
    final total = hasilFilter.length;
    final totalHalaman =
        math.max(1, (total / perHalaman).ceil());

    if (halamanAktif > totalHalaman) {
      halamanAktif = totalHalaman;
    }

    final mulai = (halamanAktif - 1) * perHalaman;
    final selesai = math.min(total, mulai + perHalaman);
    final dataHalaman = total == 0
        ? <Map<String, String>>[]
        : hasilFilter.sublist(mulai, selesai);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7F8),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back, color: biru),
        ),
        title: Text(
          'Data Guru',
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
                        hintText: 'Cari nama, NIP, atau kategori...',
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
                    onPressed: bukaTambahGuru,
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
                          'Tambah Guru',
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
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('Gagal mengambil data guru'),
                              const SizedBox(height: 8),
                              Text(
                                pesanError!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 11),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                onPressed: ambilDataGuru,
                                child: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        )
                      : dataHalaman.isEmpty
                          ? const Center(
                              child: Text('Guru tidak ditemukan'),
                            )
                          : RefreshIndicator(
                              onRefresh: ambilDataGuru,
                              child: ListView.builder(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                itemCount: dataHalaman.length,
                                itemBuilder: (context, index) {
                                  return kartuGuru(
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