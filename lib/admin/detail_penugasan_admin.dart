
import 'package:flutter/material.dart';

class DetailPenugasanAdmin extends StatefulWidget {
  final Map<String, dynamic> data;

  const DetailPenugasanAdmin({
    super.key,
    required this.data,
  });

  @override
  State<DetailPenugasanAdmin> createState() =>
      _DetailPenugasanAdminState();
}

class _DetailPenugasanAdminState
    extends State<DetailPenugasanAdmin> {
  final Color biru = const Color(0xFF293B95);
  final Color biruMuda = const Color(0xFF65A9C3);

  final TextEditingController catatanController =
      TextEditingController();

  String? petugasDipilih;

  final List<String> daftarPetugas = [
    'Sapras',
    'Guru BK',
    'Waka Kurikulum',
    'Petugas Kebersihan',
  ];

  @override
  void dispose() {
    catatanController.dispose();
    super.dispose();
  }

  void tugaskanPetugas() {
    if (petugasDipilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih petugas terlebih dahulu'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Penugasan Berhasil',
          style: TextStyle(
            color: biru,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Pengaduan berhasil ditugaskan kepada $petugasDipilih.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(this.context);
            },
            child: Text(
              'OK',
              style: TextStyle(color: biru),
            ),
          ),
        ],
      ),
    );
  }

  Widget bagianJudul(String judul) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        judul,
        style: TextStyle(
          color: biru,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget informasi(String label, String isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isi,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: biru,
          ),
        ),
        title: Text(
          'Detail Pengaduan',
          style: TextStyle(
            color: biru,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        centerTitle: true,
      ),

      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // INFORMASI PENGADUAN
                bagianJudul('Informasi Laporan Siswa'),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F9FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFE0E6E8),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      informasi(
                        'Judul Pengaduan',
                        data['deskripsi'] ?? '-',
                      ),

                      informasi(
                        'Kategori',
                        data['kategori'] ?? 'Belum ditentukan',
                      ),

                      informasi(
                        'Tanggal',
                        data['tanggal'] ?? '-',
                      ),

                      informasi(
                        'Status',
                        data['status'] ?? 'Menunggu',
                      ),

                      informasi(
                        'Dikirim Oleh',
                        data['nama_siswa'] ?? 'Informasi belum tersedia',
                      ),

                      const Text(
                        'Deskripsi Pengaduan',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 11,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        data['deskripsi'] ?? '-',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),

                      const SizedBox(height: 15),

                      const Text(
                        'Foto Bukti',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 11,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Container(
                        height: 145,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF2F5),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_outlined,
                              size: 42,
                              color: biruMuda,
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'Foto bukti belum tersedia',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // PENUGASAN PETUGAS
                bagianJudul('Guru yang Ditugaskan'),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFDDE5E8),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tugaskan Ke',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 7),

                      DropdownButtonFormField<String>(
                        value: petugasDipilih,
                        isExpanded: true,
                        hint: const Text(
                          'Pilih Petugas',
                          style: TextStyle(fontSize: 12),
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFF5F8FA),
                          contentPadding:
                              const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFFD6E0E5),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFFD6E0E5),
                            ),
                          ),
                        ),
                        items: daftarPetugas.map((petugas) {
                          return DropdownMenuItem<String>(
                            value: petugas,
                            child: Text(
                              petugas,
                              style: const TextStyle(fontSize: 12),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            petugasDipilih = value;
                          });
                        },
                      ),

                      const SizedBox(height: 17),

                      const Text(
                        'Catatan (Opsional)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 7),

                      TextField(
                        controller: catatanController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Tambahkan catatan penugasan...',
                          hintStyle: const TextStyle(fontSize: 11),
                          filled: true,
                          fillColor: const Color(0xFFF5F8FA),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Color(0xFFD6E0E5),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // TOMBOL PENUGASAN
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: tugaskanPetugas,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8BCF9B),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: const Text(
                      'Terima & Tugaskan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // DEKORASI GELOMBANG BAWAH
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Container(
                height: 12,
                decoration: BoxDecoration(
                  color: biruMuda.withOpacity(0.18),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.elliptical(200, 25),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
