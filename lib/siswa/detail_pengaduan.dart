import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_colors.dart';
import '../constants/app_fonts.dart';

// MODEL DATA PENGADUAN
class DataPengaduan {
  final String judul;
  final String kategori;
  final String tanggal;
  final String status;
  final IconData icon;
  final String deskripsi;
  final String pengirim;
  final String tanggapan;

  // Foto asli dari Siswa
  final String foto;

  // Foto bukti penanganan dari Petugas
  final String fotoBuktiPetugas;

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
    this.fotoBuktiPetugas = '',
  });
}

class DetailPengaduan extends StatefulWidget {
  final DataPengaduan data;

  const DetailPengaduan({
    super.key,
    required this.data,
  });

  @override
  State<DetailPengaduan> createState() => _DetailPengaduanState();
}

class _DetailPengaduanState extends State<DetailPengaduan> {
  // FOTO ASLI SISWA
  String? fotoUrl;
  bool loadingFoto = false;
  bool gagalMemuatFoto = false;

  // FOTO BUKTI PETUGAS
  String? fotoBuktiPetugasUrl;
  bool loadingFotoPetugas = false;
  bool gagalMemuatFotoPetugas = false;

  @override
  void initState() {
    super.initState();

    buatSignedUrl();
    buatSignedUrlFotoPetugas();
  }

  // =======================================================
  // SIGNED URL FOTO ASLI SISWA
  // =======================================================

  Future<void> buatSignedUrl() async {
    final String pathFoto = widget.data.foto.trim();

    if (pathFoto.isEmpty) return;

    if (pathFoto.startsWith('http')) {
      if (!mounted) return;

      setState(() {
        fotoUrl = pathFoto;
      });

      return;
    }

    if (!mounted) return;

    setState(() {
      loadingFoto = true;
    });

    try {
      String path = pathFoto;

      if (path.startsWith('bukti-pengaduan/')) {
        path = path.replaceFirst('bukti-pengaduan/', '');
      }

      path = path.replaceFirst(RegExp(r'^/'), '');

      final String url = await Supabase.instance.client.storage
          .from('bukti-pengaduan')
          .createSignedUrl(path, 3600);

      if (!mounted) return;

      setState(() {
        fotoUrl = url;
        loadingFoto = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat foto pengaduan: $e');

      if (!mounted) return;

      setState(() {
        loadingFoto = false;
        gagalMemuatFoto = true;
      });
    }
  }

  // =======================================================
  // SIGNED URL FOTO BUKTI PETUGAS
  // =======================================================

  Future<void> buatSignedUrlFotoPetugas() async {
    final String pathFoto =
        widget.data.fotoBuktiPetugas.trim();

    if (pathFoto.isEmpty) return;

    if (pathFoto.startsWith('http')) {
      if (!mounted) return;

      setState(() {
        fotoBuktiPetugasUrl = pathFoto;
      });

      return;
    }

    if (!mounted) return;

    setState(() {
      loadingFotoPetugas = true;
    });

    try {
      String path = pathFoto;

      if (path.startsWith('bukti-pengaduan/')) {
        path = path.replaceFirst('bukti-pengaduan/', '');
      }

      path = path.replaceFirst(RegExp(r'^/'), '');

      final String url = await Supabase.instance.client.storage
          .from('bukti-pengaduan')
          .createSignedUrl(path, 3600);

      if (!mounted) return;

      setState(() {
        fotoBuktiPetugasUrl = url;
        loadingFotoPetugas = false;
      });
    } catch (e) {
      debugPrint('Gagal memuat foto bukti Petugas: $e');

      if (!mounted) return;

      setState(() {
        loadingFotoPetugas = false;
        gagalMemuatFotoPetugas = true;
      });
    }
  }

  // =======================================================
  // NAMA PETUGAS SESUAI KATEGORI PENGADUAN
  // =======================================================

  String get namaPetugas {
    final String kategori = widget.data.kategori.trim().toLowerCase();

    switch (kategori) {
      case 'fasilitas':
        return 'Petugas Sapras';
      case 'kurikulum':
        return 'Petugas Kurikulum';
      case 'kesiswaan':
        return 'Petugas Kesiswaan';
      case 'kebersihan':
        return 'Petugas Kebersihan';
      default:
        // kategori lain otomatis memakai nama kategorinya
        return 'Petugas ${widget.data.kategori}';
    }
  }

  // =======================================================
  // BUILD
  // =======================================================

  @override
  Widget build(BuildContext context) {
    final Color biru = AppColors.biruTua;
    final data = widget.data;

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
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: biru,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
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
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: biru,
                                  ),
                                ),
                                Text(
                                  data.kategori,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                ),
                                Text(
                                  data.tanggal,
                                  style: const TextStyle(
                                    fontSize: 10,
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
                              borderRadius:
                                  BorderRadius.circular(15),
                            ),
                            child: Text(
                              data.status,
                              style: const TextStyle(
                                fontSize: 13,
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
                          fontSize: 12,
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

                      // FOTO ASLI SISWA
                      Text(
                        'Foto Pengaduan:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: biru,
                        ),
                      ),

                      const SizedBox(height: 10),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: _tampilanFoto(),
                      ),

                      const SizedBox(height: 18),

                      // FOTO BUKTI PETUGAS
                      // HANYA MUNCUL JIKA PATH FOTO TERSEDIA
                      if (data.fotoBuktiPetugas.trim().isNotEmpty) ...[
                        Text(
                          'Foto Bukti Penanganan:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: biru,
                          ),
                        ),

                        const SizedBox(height: 10),

                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: _tampilanFotoPetugas(),
                        ),

                        const SizedBox(height: 18),
                      ],

                      barisInformasi(
                        'Dikirim Oleh:',
                        data.pengirim,
                        biru,
                      ),

                      const Divider(height: 25),

                      // TANGGAPAN TERBARU
                      Text(
                        'Tanggapan Terbaru',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.biruTua,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.hijauKebiruan,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.account_circle,
                                  color: AppColors.biruTua,
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  namaPetugas,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.biruTua,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            Text(
                              data.tanggapan,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black87,
                              ),
                            ),
                          ],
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

  // =======================================================
  // TAMPILAN FOTO ASLI SISWA
  // =======================================================

  Widget _tampilanFoto() {
    if (widget.data.foto.trim().isEmpty) {
      return _placeholderFoto(
        'Belum ada foto pengaduan',
      );
    }

    if (loadingFoto) {
      return _loadingFoto();
    }

    if (gagalMemuatFoto || fotoUrl == null) {
      return _errorFoto();
    }

    return Image.network(
      fotoUrl!,
      height: 160,
      width: 200,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _errorFoto();
      },
    );
  }

  // =======================================================
  // TAMPILAN FOTO BUKTI PETUGAS
  // =======================================================

  Widget _tampilanFotoPetugas() {
    if (loadingFotoPetugas) {
      return _loadingFoto();
    }

    if (gagalMemuatFotoPetugas ||
        fotoBuktiPetugasUrl == null) {
      return _errorFoto();
    }

    return Image.network(
      fotoBuktiPetugasUrl!,
      height: 160,
      width: 200,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _errorFoto();
      },
    );
  }

  // =======================================================
  // WIDGET BANTUAN FOTO
  // =======================================================

  Widget _placeholderFoto(String pesan) {
    return Container(
      height: 120,
      width: 200,
      color: AppColors.hijauKebiruan,
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          pesan,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.black54,
          ),
        ),
      ),
    );
  }

  Widget _loadingFoto() {
    return Container(
      height: 120,
      width: 200,
      color: AppColors.hijauKebiruan,
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _errorFoto() {
    return Container(
      height: 120,
      width: 200,
      color: AppColors.hijauKebiruan,
      child: const Icon(
        Icons.broken_image_outlined,
        size: 35,
      ),
    );
  }

  // =======================================================
  // BARIS INFORMASI DETAIL
  // =======================================================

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