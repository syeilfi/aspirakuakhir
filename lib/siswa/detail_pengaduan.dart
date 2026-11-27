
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
  String? fotoUrl;
  bool loadingFoto = false;
  bool gagalMemuatFoto = false;

  @override
  void initState() {
    super.initState();
    buatSignedUrl();
  }

  // MEMBUAT SIGNED URL UNTUK FOTO DARI STORAGE PRIVATE
  Future<void> buatSignedUrl() async {
    final String pathFoto = widget.data.foto.trim();

    if (pathFoto.isEmpty) {
      return;
    }

    // Jika sudah berupa URL, langsung gunakan.
    if (pathFoto.startsWith('http')) {
      setState(() {
        fotoUrl = pathFoto;
      });
      return;
    }

    setState(() {
      loadingFoto = true;
    });

    try {
      String path = pathFoto;

      // Menghapus nama bucket jika ikut tersimpan di path.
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
                              borderRadius: BorderRadius.circular(15),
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

                      // FOTO BUKTI
                      Text(
                        'Foto Bukti:',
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

                      const SizedBox(height: 15),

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
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                                  'Petugas Sapras',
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

  // TAMPILAN FOTO
  Widget _tampilanFoto() {
    if (widget.data.foto.trim().isEmpty) {
      return Container(
        height: 120,
        width: 150,
        color: AppColors.hijauKebiruan,
        child: const Icon(Icons.image_not_supported_outlined),
      );
    }

    if (loadingFoto) {
      return Container(
        height: 120,
        width: 150,
        color: AppColors.hijauKebiruan,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (gagalMemuatFoto || fotoUrl == null) {
      return Container(
        height: 120,
        width: 150,
        color: AppColors.hijauKebiruan,
        child: const Icon(
          Icons.broken_image_outlined,
          size: 35,
        ),
      );
    }

    return Image.network(
      fotoUrl!,
      height: 120,
      width: 150,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 120,
          width: 150,
          color: AppColors.hijauKebiruan,
          child: const Icon(
            Icons.broken_image_outlined,
            size: 35,
          ),
        );
      },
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
