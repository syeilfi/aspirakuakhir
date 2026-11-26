
import 'package:flutter/material.dart';
import 'konfirmasi_penugasan_admin.dart';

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

  // FUNGSI PENUGASAN PETUGAS
  void tugaskanPetugas() {
    if (petugasDipilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Silakan pilih petugas terlebih dahulu',
          ),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const KonfirmasiPenugasanAdmin(),
      ),
    );
  }

  // MENGAMBIL DATA PENGADUAN
  String ambilData(String key, [String fallback = '-']) {
    final value = widget.data[key];

    if (value == null || value.toString().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  // JUDUL BAGIAN
  Widget labelBagian(String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        teks,
        style: TextStyle(
          color: biru,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // BARIS INFORMASI
  Widget barisInformasi(String label, String isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 65,
            child: Text(
              '$label :',
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF293B95),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              isi,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // FOTO BUKTI
  Widget fotoBukti() {
    final foto = widget.data['foto_url'] ??
        widget.data['foto'];

    if (foto != null && foto.toString().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          foto.toString(),
          height: 85,
          width: 110,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return placeholderFoto();
          },
        ),
      );
    }

    return placeholderFoto();
  }

  // FOTO PENGGANTI JIKA BELUM ADA
  Widget placeholderFoto() {
    return Container(
      height: 85,
      width: 110,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2F5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_outlined,
            color: biruMuda,
            size: 30,
          ),
          const SizedBox(height: 4),
          const Text(
            'Foto belum tersedia',
            style: TextStyle(
              fontSize: 9,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  // KARTU INFORMASI LAPORAN
  Widget kartuLaporan() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFDDE7E8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // BAGIAN ATAS KARTU
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCECF0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.category_outlined,
                  color: biru,
                  size: 25,
                ),
              ),

              const SizedBox(width: 9),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ambilData('judul'),
                      style: TextStyle(
                        color: biru,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ambilData('tanggal'),
                      style: const TextStyle(
                        fontSize: 9,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFDDEEF1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  ambilData('status', 'Menunggu'),
                  style: TextStyle(
                    color: biru,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Divider(
            color: Colors.grey.shade300,
            height: 1,
          ),

          const SizedBox(height: 9),

          Text(
            'Informasi Pengaduan',
            style: TextStyle(
              color: biru,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 7),

          barisInformasi(
            'Kategori',
            ambilData('kategori', 'Belum ditentukan'),
          ),

          barisInformasi(
            'Lokasi',
            ambilData(
              'lokasi',
              'Informasi belum tersedia',
            ),
          ),

          barisInformasi(
            'Deskripsi',
            ambilData('deskripsi'),
          ),

          const SizedBox(height: 7),

          const Text(
            'Foto Bukti :',
            style: TextStyle(
              color: Color(0xFF293B95),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 6),

          fotoBukti(),

          const SizedBox(height: 9),

          barisInformasi(
            'Dikirim Oleh',
            ambilData(
              'nama_siswa',
              'Informasi belum tersedia',
            ),
          ),
        ],
      ),
    );
  }

  // KARTU PENUGASAN
  Widget kartuPenugasan() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFDDE7E8),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tugaskan Ke',
            style: TextStyle(
              fontSize: 10,
              color: Color(0xFF293B95),
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 7),

          DropdownButtonFormField<String>(
            value: petugasDipilih,
            isExpanded: true,
            hint: const Text(
              'Pilih Petugas',
              style: TextStyle(fontSize: 10),
            ),
            icon: Icon(
              Icons.arrow_drop_down,
              color: biruMuda,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFEAF3F2),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: BorderSide(
                  color: biruMuda.withOpacity(0.3),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: BorderSide(
                  color: biruMuda.withOpacity(0.3),
                ),
              ),
            ),
            items: daftarPetugas.map((petugas) {
              return DropdownMenuItem<String>(
                value: petugas,
                child: Text(
                  petugas,
                  style: const TextStyle(fontSize: 10),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                petugasDipilih = value;
              });
            },
          ),

          const SizedBox(height: 14),

          const Text(
            'Catatan (Opsional)',
            style: TextStyle(
              fontSize: 10,
              color: Color(0xFF293B95),
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 7),

          TextField(
            controller: catatanController,
            maxLines: 4,
            style: const TextStyle(fontSize: 10),
            decoration: InputDecoration(
              hintText: 'Tambahkan catatan penugasan...',
              hintStyle: const TextStyle(fontSize: 10),
              filled: true,
              fillColor: const Color(0xFFEAF3F2),
              contentPadding: const EdgeInsets.all(10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: BorderSide(
                  color: biruMuda.withOpacity(0.3),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(7),
                borderSide: BorderSide(
                  color: biruMuda.withOpacity(0.3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // GELOMBANG BAGIAN BAWAH
  Widget gelombangBawah() {
    return SizedBox(
      height: 75,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipPath(
              clipper: GelombangKedua(),
              child: Container(
                color: biruMuda,
              ),
            ),
          ),

          Positioned.fill(
            child: ClipPath(
              clipper: GelombangPertama(),
              child: Container(
                color: biru,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            size: 20,
          ),
        ),
        title: Text(
          'Detail Pengaduan',
          style: TextStyle(
            color: biru,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
      ),

      body: Stack(
        children: [
          // GELOMBANG DI BELAKANG
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: gelombangBawah(),
            ),
          ),

          // KONTEN DI DEPAN GELOMBANG
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              16, 5, 16, 115,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // INFORMASI LAPORAN
                labelBagian('Laporan Siswa'),

                kartuLaporan(),

                const SizedBox(height: 18),

                // PENUGASAN PETUGAS
                labelBagian('Guru yang Ditugaskan'),

                kartuPenugasan(),

                const SizedBox(height: 18),

                // TOMBOL PENUGASAN
                SizedBox(
                  width: double.infinity,
                  height: 38,
                  child: ElevatedButton(
                    onPressed: tugaskanPetugas,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8BCF9B),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 14,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Terima & Tugaskan',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// GELOMBANG BIRU MUDA
class GelombangKedua extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(0, size.height * 0.35);

    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.05,
      size.width * 0.50,
      size.height * 0.45,
    );

    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.85,
      size.width,
      size.height * 0.35,
    );

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(
    covariant CustomClipper<Path> oldClipper,
  ) {
    return false;
  }
}

// GELOMBANG BIRU TUA
class GelombangPertama extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();

    path.moveTo(0, size.height * 0.55);

    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.25,
      size.width * 0.50,
      size.height * 0.65,
    );

    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 1.05,
      size.width,
      size.height * 0.55,
    );

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(
    covariant CustomClipper<Path> oldClipper,
  ) {
    return false;
  }
}
