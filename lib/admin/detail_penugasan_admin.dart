
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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

  final supabase = Supabase.instance.client;

  int? petugasDipilih;

  List<Map<String, dynamic>> daftarPetugas = [];

  bool memuatPetugas = true;
  bool menyimpanPenugasan = false;

  bool isAnonim = false;
  bool identitasAdminTerbuka = false;
  bool memuatIdentitas = true;
  bool mengubahIdentitas = false;

  String namaSiswaTampil = 'Anonim';

  String? errorPetugas;

  late Future<String?> futureFoto;

  @override
  void initState() {
    super.initState();

    debugPrint('===== CEK DATA DETAIL ADMIN =====');
    debugPrint('SEMUA DATA: ${widget.data}');
    debugPrint('FOTO BUKTI: ${widget.data['foto_bukti']}');
    debugPrint('FOTO: ${widget.data['foto']}');
    debugPrint('FOTO URL: ${widget.data['foto_url']}');
    debugPrint('ID PENGADUAN: ${widget.data['id_pengaduan']}');

    futureFoto = ambilFoto();

    ambilDaftarPetugas();
    muatIdentitasPengaduan();
  }

  @override
  void dispose() {
    catatanController.dispose();
    super.dispose();
  }

  // ==========================================
  // MEMBACA NILAI BOOLEAN
  // ==========================================
  bool nilaiBoolean(dynamic nilai) {
    if (nilai == true) return true;
    if (nilai == false || nilai == null) return false;

    return nilai.toString().toLowerCase() == 'true';
  }

  // ==========================================
  // MEMUAT IDENTITAS PENGADUAN
  // ==========================================
  Future<void> muatIdentitasPengaduan() async {
    try {
      final idPengaduan = widget.data['id_pengaduan'];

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

      final anonim = nilaiBoolean(hasil['is_anonim']);

      final identitasTerbuka =
          nilaiBoolean(hasil['identitas_admin_terbuka']);

      String nama = 'Informasi belum tersedia';

      final idSiswa = hasil['id_siswa'];

      if (anonim && !identitasTerbuka) {
        nama = 'Anonim';
      } else if (idSiswa != null) {
        final siswa = await supabase
            .from('siswa')
            .select('nama_siswa')
            .eq('id_siswa', idSiswa)
            .maybeSingle();

        nama = siswa?['nama_siswa']?.toString() ??
            widget.data['nama_siswa']?.toString() ??
            'Informasi belum tersedia';
      }

      if (!mounted) return;

      setState(() {
        isAnonim = anonim;
        identitasAdminTerbuka = identitasTerbuka;
        namaSiswaTampil = nama;
        memuatIdentitas = false;
      });

      debugPrint('===== IDENTITAS DETAIL ADMIN =====');
      debugPrint('ANONIM: $isAnonim');
      debugPrint('IDENTITAS TERBUKA: $identitasAdminTerbuka');
      debugPrint('NAMA: $namaSiswaTampil');
    } catch (e) {
      debugPrint('Gagal memuat identitas detail Admin: $e');

      if (!mounted) return;

      setState(() {
        memuatIdentitas = false;
        namaSiswaTampil = 'Gagal memuat identitas';
      });
    }
  }

  // ==========================================
  // LIHAT / SEMBUNYIKAN IDENTITAS
  // ==========================================
  Future<void> toggleIdentitasAdmin() async {
    if (mengubahIdentitas) return;

    setState(() {
      mengubahIdentitas = true;
    });

    try {
      final idPengaduan = widget.data['id_pengaduan'];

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

      final anonim = nilaiBoolean(hasil['is_anonim']);

      if (!anonim) {
        throw Exception(
          'Pengaduan ini tidak menggunakan identitas anonim.',
        );
      }

      final statusLama =
          nilaiBoolean(hasil['identitas_admin_terbuka']);

      final statusBaru = !statusLama;

      String namaBaru = 'Anonim';

      if (statusBaru) {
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
          throw Exception('Data siswa tidak ditemukan.');
        }

        namaBaru =
            siswa['nama_siswa']?.toString() ?? 'Nama tidak tersedia';

        if (namaBaru.trim().isEmpty) {
          throw Exception('Nama siswa kosong.');
        }
      }

      // Hanya mengubah identitas Admin.
      final update = await supabase
          .from('pengaduan')
          .update({
            'identitas_admin_terbuka': statusBaru,
          })
          .eq('id_pengaduan', idPengaduan)
          .select('id_pengaduan');

      if (update.isEmpty) {
        throw Exception(
          'Identitas gagal diperbarui. Periksa izin database.',
        );
      }

      if (!mounted) return;

      setState(() {
        isAnonim = true;
        identitasAdminTerbuka = statusBaru;
        namaSiswaTampil = namaBaru;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            statusBaru
                ? 'Identitas siswa berhasil ditampilkan.'
                : 'Identitas siswa berhasil disembunyikan.',
          ),
        ),
      );
    } catch (e) {
      debugPrint('Gagal mengubah identitas detail Admin: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah identitas: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          mengubahIdentitas = false;
        });
      }
    }
  }

  // ==========================================
  // MENGAMBIL DATA PETUGAS AKTIF
  // ==========================================
  Future<void> ambilDaftarPetugas() async {
    try {
      final response = await supabase
          .from('petugas')
          .select(
            'id_petugas, nama_petugas, jabatan, akun!inner(status)',
          )
          .eq('akun.status', 'aktif')
          .order('nama_petugas');

      if (!mounted) return;

      setState(() {
        daftarPetugas =
            List<Map<String, dynamic>>.from(response);
        memuatPetugas = false;
        errorPetugas = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        memuatPetugas = false;
        errorPetugas = e.toString();
      });

      debugPrint('Gagal mengambil petugas: $e');
    }
  }

  // ==========================================
  // MENGAMBIL ID ADMIN
  // ==========================================
  Future<int> ambilIdAdmin() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Admin belum login.');
    }

    final akunAdmin = await supabase
        .from('akun')
        .select('id_akun, role')
        .eq('auth_user_id', user.id)
        .maybeSingle();

    if (akunAdmin == null) {
      throw Exception('Data akun Admin tidak ditemukan.');
    }

    if (akunAdmin['role'] != 'admin') {
      throw Exception('Akun yang login bukan Admin.');
    }

    final dataAdmin = await supabase
        .from('admin')
        .select('id_admin')
        .eq('id_akun', akunAdmin['id_akun'])
        .maybeSingle();

    if (dataAdmin == null || dataAdmin['id_admin'] == null) {
      throw Exception('Data Admin tidak ditemukan.');
    }

    final idAdmin = int.tryParse(
      dataAdmin['id_admin'].toString(),
    );

    if (idAdmin == null) {
      throw Exception('ID Admin tidak valid.');
    }

    debugPrint('ID ADMIN LOGIN: $idAdmin');

    return idAdmin;
  }

  // ==========================================
  // MENYIMPAN PENUGASAN
  // ==========================================
  Future<void> tugaskanPetugas() async {
    if (petugasDipilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih petugas terlebih dahulu.'),
        ),
      );
      return;
    }

    final idPengaduan = int.tryParse(
      widget.data['id_pengaduan'].toString(),
    );

    if (idPengaduan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID pengaduan tidak ditemukan.'),
        ),
      );
      return;
    }

    setState(() {
      menyimpanPenugasan = true;
    });

    try {
      final idAdmin = await ambilIdAdmin();

      final penugasanLama = await supabase
          .from('penugasan')
          .select('id_penugasan')
          .eq('id_pengaduan', idPengaduan)
          .maybeSingle();

      if (penugasanLama != null) {
        throw Exception(
          'Pengaduan ini sudah memiliki penugasan.',
        );
      }

      final hasil = await supabase
          .from('penugasan')
          .insert({
            'id_pengaduan': idPengaduan,
            'id_petugas': petugasDipilih,
            'id_admin': idAdmin,
            'catatan': catatanController.text.trim().isEmpty
                ? null
                : catatanController.text.trim(),
            'status_penugasan': 'Ditugaskan',
          })
          .select('id_penugasan, id_admin, id_petugas')
          .single();

      debugPrint('PENUGASAN BERHASIL: $hasil');

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              const KonfirmasiPenugasanAdmin(),
        ),
      );
    } catch (e) {
      debugPrint('Gagal menyimpan penugasan: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          menyimpanPenugasan = false;
        });
      }
    }
  }

  // ==========================================
  // MENGAMBIL DATA PENGADUAN
  // ==========================================
  String ambilData(String key, [String fallback = '-']) {
    final value = widget.data[key];

    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  // ==========================================
  // MENGAMBIL FOTO BUKTI
  // ==========================================
  Future<String?> ambilFoto() async {
    try {
      debugPrint('===== PROSES AMBIL FOTO =====');

      final fotoUrl =
          widget.data['foto_url']?.toString().trim() ?? '';

      if (fotoUrl.startsWith('https://') ||
          fotoUrl.startsWith('http://')) {
        debugPrint('Menggunakan foto_url: $fotoUrl');
        return fotoUrl;
      }

      String foto =
          widget.data['foto_bukti']?.toString().trim() ?? '';

      if (foto.isEmpty || foto == 'null' || foto == '-') {
        foto = widget.data['foto']?.toString().trim() ?? '';
      }

      if (foto.isEmpty || foto == 'null' || foto == '-') {
        debugPrint('PATH FOTO TIDAK DITEMUKAN');
        return null;
      }

      if (foto.startsWith('https://') ||
          foto.startsWith('http://')) {
        return foto;
      }

      foto = foto.replaceFirst(RegExp(r'^/+'), '');

      if (foto.startsWith('bukti-pengaduan/')) {
        foto = foto.replaceFirst('bukti-pengaduan/', '');
      }

      debugPrint('PATH FOTO STORAGE: $foto');

      final url = await supabase.storage
          .from('bukti-pengaduan')
          .createSignedUrl(foto, 3600);

      debugPrint('SIGNED URL FOTO: $url');

      return url;
    } catch (e) {
      debugPrint('GAGAL MENGAMBIL FOTO: $e');
      return null;
    }
  }

  // ==========================================
  // LABEL BAGIAN
  // ==========================================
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

  // ==========================================
  // BARIS INFORMASI
  // ==========================================
  Widget barisInformasi(String label, String isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 75,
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

  // ==========================================
  // INFORMASI IDENTITAS SISWA
  // ==========================================
  Widget bagianIdentitas() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        barisInformasi(
          'Dikirim Oleh',
          memuatIdentitas
              ? 'Memuat identitas...'
              : namaSiswaTampil,
        ),

        if (!memuatIdentitas && isAnonim) ...[
          const SizedBox(height: 5),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: mengubahIdentitas
                  ? null
                  : toggleIdentitasAdmin,
              style: TextButton.styleFrom(
                foregroundColor: biru,
                padding: const EdgeInsets.symmetric(
                  horizontal: 0,
                  vertical: 4,
                ),
                minimumSize: Size.zero,
                tapTargetSize:
                    MaterialTapTargetSize.shrinkWrap,
              ),
              icon: mengubahIdentitas
                  ? const SizedBox(
                      width: 13,
                      height: 13,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : Icon(
                      identitasAdminTerbuka
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 14,
                    ),
              label: Text(
                mengubahIdentitas
                    ? 'Memproses...'
                    : identitasAdminTerbuka
                        ? 'Sembunyikan Identitas'
                        : 'Lihat Identitas',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ==========================================
  // TAMPILAN FOTO
  // ==========================================
  Widget fotoBukti() {
    return FutureBuilder<String?>(
      future: futureFoto,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return Container(
            height: 100,
            width: 130,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF293B95),
              ),
            ),
          );
        }

        if (snapshot.hasError ||
            snapshot.data == null ||
            snapshot.data!.isEmpty) {
          return placeholderFoto('Foto belum tersedia');
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            snapshot.data!,
            height: 100,
            width: 130,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;

              return Container(
                height: 100,
                width: 130,
                color: const Color(0xFFEAF2F5),
                child: const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              debugPrint('ERROR MENAMPILKAN FOTO: $error');

              return placeholderFoto(
                'Foto gagal ditampilkan',
              );
            },
          ),
        );
      },
    );
  }

  Widget placeholderFoto(String pesan) {
    return Container(
      height: 85,
      width: 130,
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
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 9,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // KARTU INFORMASI LAPORAN
  // ==========================================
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
                      ambilData(
                        'tanggal',
                        ambilData('tanggal_pengaduan'),
                      ),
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
            ambilData('lokasi', 'Informasi belum tersedia'),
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
          bagianIdentitas(),
        ],
      ),
    );
  }

  // ==========================================
  // DROPDOWN PETUGAS
  // ==========================================
  Widget dropdownPetugas() {
    if (memuatPetugas) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF3F2),
          borderRadius: BorderRadius.circular(7),
        ),
        child: const Row(
          children: [
            SizedBox(
              height: 16,
              width: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'Memuat daftar petugas...',
              style: TextStyle(fontSize: 10),
            ),
          ],
        ),
      );
    }

    if (errorPetugas != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Daftar petugas gagal dimuat.',
            style: TextStyle(
              fontSize: 10,
              color: Colors.red,
            ),
          ),
          TextButton.icon(
            onPressed: ambilDaftarPetugas,
            icon: const Icon(Icons.refresh, size: 15),
            label: const Text(
              'Coba Lagi',
              style: TextStyle(fontSize: 10),
            ),
          ),
        ],
      );
    }

    if (daftarPetugas.isEmpty) {
      return const Text(
        'Belum ada data petugas.',
        style: TextStyle(
          fontSize: 10,
          color: Colors.black54,
        ),
      );
    }

    return DropdownButtonFormField<int>(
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
        final id = int.parse(
          petugas['id_petugas'].toString(),
        );

        final nama =
            petugas['nama_petugas']?.toString() ?? 'Petugas';

        final jabatan = petugas['jabatan']?.toString();

        return DropdownMenuItem<int>(
          value: id,
          child: Text(
            jabatan == null || jabatan.isEmpty
                ? nama
                : '$nama - $jabatan',
            style: const TextStyle(fontSize: 10),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: menyimpanPenugasan
          ? null
          : (value) {
              setState(() {
                petugasDipilih = value;
              });
            },
    );
  }

  // ==========================================
  // KARTU PENUGASAN
  // ==========================================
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
          dropdownPetugas(),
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
            enabled: !menyimpanPenugasan,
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

  // ==========================================
  // GELOMBANG BAWAH
  // ==========================================
  Widget gelombangBawah() {
    return SizedBox(
      height: 75,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipPath(
              clipper: GelombangKedua(),
              child: Container(color: biruMuda),
            ),
          ),
          Positioned.fill(
            child: ClipPath(
              clipper: GelombangPertama(),
              child: Container(color: biru),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAMPILAN HALAMAN
  // ==========================================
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
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: gelombangBawah(),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 5, 16, 115),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                labelBagian('Laporan Siswa'),
                kartuLaporan(),
                const SizedBox(height: 18),
                labelBagian('Guru yang Ditugaskan'),
                kartuPenugasan(),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 38,
                  child: ElevatedButton(
                    onPressed: menyimpanPenugasan
                        ? null
                        : tugaskanPetugas,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8BCF9B),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          const Color(0xFFB8DCC0),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: menyimpanPenugasan
                        ? const SizedBox(
                            height: 17,
                            width: 17,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle, size: 14),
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

// ==========================================
// GELOMBANG KEDUA
// ==========================================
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

// ==========================================
// GELOMBANG PERTAMA
// ==========================================
class GelombangPertama extends CustomClipper<Path> {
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
