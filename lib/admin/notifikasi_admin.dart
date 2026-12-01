
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'daftar_pengaduan.dart';
import 'detail_penugasan_admin.dart';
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
  final supabase = Supabase.instance.client;

  bool sedangMemuat = true;
  String? pesanError;

  List<Map<String, dynamic>> daftarNotifikasi = [];

  final Set<String> sedangMengubahIdentitas = {};

  @override
  void initState() {
    super.initState();
    ambilNotifikasi();
  }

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

  bool nilaiBoolean(dynamic nilai) {
    if (nilai is bool) return nilai;

    return nilai.toString().toLowerCase() == 'true' ||
        nilai.toString() == '1';
  }

  String formatTanggal(dynamic nilai) {
    if (nilai == null) return '-';

    final tanggal = DateTime.tryParse(nilai.toString());

    if (tanggal == null) return nilai.toString();

    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  String formatWaktu(dynamic nilai) {
    if (nilai == null) return '-';

    final tanggal = DateTime.tryParse(nilai.toString());

    if (tanggal == null) return '-';

    final waktuLokal = tanggal.toLocal();

    final jam = waktuLokal.hour.toString().padLeft(2, '0');
    final menit = waktuLokal.minute.toString().padLeft(2, '0');

    return '$jam.$menit WIB';
  }

  IconData iconKategori(String kategori) {
    final nama = kategori.toLowerCase();

    if (nama.contains('fasilitas')) {
      return Icons.chair;
    } else if (nama.contains('kurikulum')) {
      return Icons.calendar_month;
    } else if (nama.contains('kesiswaan')) {
      return Icons.person;
    } else if (nama.contains('humas')) {
      return Icons.campaign;
    }

    return Icons.assignment;
  }

  Future<String?> buatUrlFoto(dynamic nilaiFoto) async {
    if (nilaiFoto == null) return null;

    String pathFoto = nilaiFoto.toString().trim();

    if (pathFoto.isEmpty) return null;

    if (pathFoto.startsWith('http://') ||
        pathFoto.startsWith('https://')) {
      return pathFoto;
    }

    pathFoto = pathFoto.replaceFirst(
      RegExp(r'^/?bukti-pengaduan/'),
      '',
    );

    try {
      final url = await supabase.storage
          .from('bukti-pengaduan')
          .createSignedUrl(pathFoto, 3600);

      return url;
    } catch (e) {
      debugPrint('Gagal membuat URL foto: $e');
      return null;
    }
  }

  // =======================================================
  // MENGAMBIL NOTIFIKASI PENGADUAN BARU
  // =======================================================

  Future<void> ambilNotifikasi() async {
    if (!mounted) return;

    setState(() {
      sedangMemuat = true;
      pesanError = null;
    });

    try {
      final responsePengaduan = await supabase
          .from('pengaduan')
          .select('''
            id_pengaduan,
            id_siswa,
            id_kategori,
            judul,
            tanggal_pengaduan,
            created_at,
            status_saat_ini,
            lokasi,
            deskripsi,
            foto_bukti,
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

      final responsePenugasan = await supabase
          .from('penugasan')
          .select('id_pengaduan');

      final Set<String> idSudahDitugaskan =
          responsePenugasan
              .map((item) => item['id_pengaduan'].toString())
              .toSet();

      final List<Map<String, dynamic>> hasil = [];

      for (final item in responsePengaduan) {
        final id = item['id_pengaduan'].toString();

        if (idSudahDitugaskan.contains(id)) {
          continue;
        }

        final status = (item['status_saat_ini'] ?? '')
            .toString()
            .trim()
            .toLowerCase();

        if (status != 'menunggu') {
          continue;
        }

        final kategoriMap = ambilRelasi(item['kategori']);
        final siswaMap = ambilRelasi(item['siswa']);

        final namaKategori =
            kategoriMap?['nama_kategori']?.toString() ?? 'Lainnya';

        final namaSiswa =
            siswaMap?['nama_siswa']?.toString() ?? '-';

        final isAnonim = nilaiBoolean(item['is_anonim']);

        final identitasAdminTerbuka =
            nilaiBoolean(item['identitas_admin_terbuka']);

        // Jika anonim dan belum dibuka, nama selalu Anonim.
        final namaSiswaTampil = isAnonim
            ? (identitasAdminTerbuka ? namaSiswa : 'Anonim')
            : namaSiswa;

        final fotoUrl = await buatUrlFoto(item['foto_bukti']);

        hasil.add({
          'id_pengaduan': item['id_pengaduan'],
          'id_siswa': item['id_siswa'],
          'id_kategori': item['id_kategori'],
          'judul': item['judul']?.toString() ??
              'Pengaduan tanpa judul',
          'deskripsi': item['deskripsi']?.toString() ?? '-',
          'lokasi': item['lokasi']?.toString() ?? '-',
          'kategori': namaKategori,

          // DATA IDENTITAS
          'is_anonim': isAnonim,
          'identitas_admin_terbuka': identitasAdminTerbuka,
          'nama_siswa': namaSiswaTampil,

          'icon': iconKategori(namaKategori),

          // DATA FOTO
          'foto_bukti': item['foto_bukti'],
          'foto': item['foto_bukti'],
          'foto_url': fotoUrl,

          'jenis': 'Baru',
          'baru': true,
          'sudah_ditugaskan': false,
          'status': 'Menunggu',

          'tanggal': formatTanggal(item['tanggal_pengaduan']),
          'waktu': formatWaktu(item['created_at']),

          'pesan_status':
              'Ada pengaduan baru yang menunggu untuk ditugaskan.',
        });
      }

      if (!mounted) return;

      setState(() {
        daftarNotifikasi = hasil;
        sedangMemuat = false;
      });

      debugPrint('Jumlah pengaduan baru: ${hasil.length}');
    } catch (e) {
      debugPrint('Gagal mengambil notifikasi: $e');

      if (!mounted) return;

      setState(() {
        sedangMemuat = false;
        pesanError = e.toString();
      });
    }
  }

  // =======================================================
  // ADMIN MELIHAT / MENYEMBUNYIKAN IDENTITAS
  // =======================================================

  Future<void> ubahIdentitasAdmin(
    Map<String, dynamic> data,
  ) async {
    final idPengaduan = data['id_pengaduan'];
    final id = idPengaduan.toString();

    if (sedangMengubahIdentitas.contains(id)) return;

    setState(() {
      sedangMengubahIdentitas.add(id);
    });

    try {
      // Ambil kondisi terbaru dari Supabase.
      final hasil = await supabase
          .from('pengaduan')
          .select(
            'id_siswa, is_anonim, identitas_admin_terbuka',
          )
          .eq('id_pengaduan', idPengaduan)
          .maybeSingle();

      if (hasil == null) {
        throw Exception('Data pengaduan tidak ditemukan.');
      }

      final isAnonim = nilaiBoolean(hasil['is_anonim']);

      if (!isAnonim) {
        throw Exception(
          'Pengaduan ini tidak menggunakan identitas anonim.',
        );
      }

      final identitasLama =
          nilaiBoolean(hasil['identitas_admin_terbuka']);

      final identitasBaru = !identitasLama;

      String namaTampilan = 'Anonim';

      // Ambil nama siswa hanya saat Admin membuka identitas.
      if (identitasBaru) {
        final idSiswa = hasil['id_siswa'];

        if (idSiswa == null) {
          throw Exception('ID siswa tidak ditemukan.');
        }

        final siswa = await supabase
            .from('siswa')
            .select('nama_siswa')
            .eq('id_siswa', idSiswa)
            .maybeSingle();

        if (siswa == null) {
          throw Exception('Nama siswa tidak ditemukan.');
        }

        namaTampilan =
            siswa['nama_siswa']?.toString() ?? '';

        if (namaTampilan.trim().isEmpty) {
          throw Exception('Nama siswa kosong.');
        }
      }

      // Update hanya identitas Admin.
      final update = await supabase
          .from('pengaduan')
          .update({
            'identitas_admin_terbuka': identitasBaru,
          })
          .eq('id_pengaduan', idPengaduan)
          .select('id_pengaduan');

      if (update.isEmpty) {
        throw Exception(
          'Perubahan tidak tersimpan. Periksa izin akses database.',
        );
      }

      if (!mounted) return;

      setState(() {
        data['is_anonim'] = true;
        data['identitas_admin_terbuka'] = identitasBaru;
        data['nama_siswa'] = namaTampilan;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            identitasBaru
                ? 'Identitas pengadu berhasil ditampilkan.'
                : 'Identitas pengadu berhasil disembunyikan.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      debugPrint('Gagal mengubah identitas Admin: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah identitas: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          sedangMengubahIdentitas.remove(id);
        });
      }
    }
  }

  // =======================================================
  // BUILD UTAMA
  // =======================================================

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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Notifikasi',
                      style: TextStyle(
                        color: biru,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: ambilNotifikasi,
                    tooltip: 'Muat ulang',
                    icon: Icon(
                      Icons.refresh,
                      color: biru,
                      size: 21,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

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
                              padding: const EdgeInsets.all(15),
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
                                  const Text(
                                    'Notifikasi gagal dimuat',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    pesanError!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 9,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton(
                                    onPressed: ambilNotifikasi,
                                    child: const Text('Coba Lagi'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : daftarNotifikasi.isEmpty
                            ? const Center(
                                child: Text(
                                  'Tidak ada pengaduan baru',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: daftarNotifikasi.length,
                                itemBuilder: (context, index) {
                                  return kartuNotifikasi(
                                    daftarNotifikasi[index],
                                  );
                                },
                              ),
              ),
            ],
          ),
        ),
      ),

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

  // =======================================================
  // KARTU NOTIFIKASI
  // =======================================================

  Widget kartuNotifikasi(Map<String, dynamic> data) {
    final bool isAnonim = nilaiBoolean(data['is_anonim']);

    final bool identitasTerbuka =
        nilaiBoolean(data['identitas_admin_terbuka']);

    final String id = data['id_pengaduan'].toString();

    final bool sedangMengubah =
        sedangMengubahIdentitas.contains(id);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailPenugasanAdmin(
              data: data,
            ),
          ),
        ).then((_) {
          ambilNotifikasi();
        });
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

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pengaduan Baru',
                    style: TextStyle(
                      color: Color(0xFF294B82),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    data['judul']?.toString() ?? '-',
                    style: const TextStyle(
                      color: Color(0xFF505050),
                      fontSize: 9,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  Row(
                    children: [
                      Icon(
                        isAnonim
                            ? Icons.person_off_outlined
                            : Icons.person_outline,
                        size: 12,
                        color: const Color(0xFF666666),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          data['nama_siswa']?.toString() ?? '-',
                          style: const TextStyle(
                            color: Color(0xFF555555),
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  if (isAnonim) ...[
                    const SizedBox(height: 3),

                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: sedangMengubah
                          ? null
                          : () {
                              ubahIdentitasAdmin(data);
                            },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 3,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (sedangMengubah)
                              const SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                ),
                              )
                            else
                              Icon(
                                identitasTerbuka
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                size: 12,
                                color: biru,
                              ),

                            const SizedBox(width: 4),

                            Text(
                              sedangMengubah
                                  ? 'Menyimpan...'
                                  : identitasTerbuka
                                      ? 'Sembunyikan identitas'
                                      : 'Lihat identitas',
                              style: TextStyle(
                                color: biru,
                                fontSize: 8,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 3),

                  Text(
                    data['pesan_status']?.toString() ?? '',
                    style: const TextStyle(
                      color: Color(0xFF666666),
                      fontSize: 8,
                    ),
                    maxLines: 2,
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

            const CircleAvatar(
              radius: 3.5,
              backgroundColor: Color(0xFFE5B93E),
            ),
          ],
        ),
      ),
    );
  }
}
