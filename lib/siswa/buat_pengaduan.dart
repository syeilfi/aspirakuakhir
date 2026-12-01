
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pengaduan_terkirim.dart';

class BuatPengaduan extends StatefulWidget {
  const BuatPengaduan({super.key});

  @override
  State<BuatPengaduan> createState() => _BuatPengaduanState();
}

class _BuatPengaduanState extends State<BuatPengaduan> {
  final lokasiController = TextEditingController();
  final deskripsiController = TextEditingController();

  final ImagePicker picker = ImagePicker();
  final supabase = Supabase.instance.client;

  XFile? fotoBukti;

  String? kategori;
  DateTime tanggal = DateTime.now();

  bool sedangMengirim = false;
  bool kirimAnonim = false;

  final Color biru = const Color(0xFF35699F);
  final Color biruMuda = const Color(0xFF65A9C3);

  @override
  void dispose() {
    lokasiController.dispose();
    deskripsiController.dispose();
    super.dispose();
  }

  String formatTanggal(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (hasil != null && mounted) {
      setState(() {
        tanggal = hasil;
      });
    }
  }

  // AMBIL FOTO
  Future<void> ambilFoto() async {
    try {
      final XFile? hasil = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (hasil != null && mounted) {
        setState(() {
          fotoBukti = hasil;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil foto: $e'),
        ),
      );
    }
  }

  // MENCARI ID SISWA YANG SEDANG LOGIN
  Future<int> ambilIdSiswa() async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Kamu belum login.');
    }

    final akun = await supabase
        .from('akun')
        .select('id_akun')
        .eq('auth_user_id', user.id)
        .maybeSingle();

    if (akun == null) {
      throw Exception('Data akun tidak ditemukan.');
    }

    final siswa = await supabase
        .from('siswa')
        .select('id_siswa')
        .eq('id_akun', akun['id_akun'])
        .maybeSingle();

    if (siswa == null) {
      throw Exception('Data siswa tidak ditemukan.');
    }

    return (siswa['id_siswa'] as num).toInt();
  }

  // MENCARI ID KATEGORI
  Future<int> ambilIdKategori() async {
    final hasil = await supabase
        .from('kategori')
        .select('id_kategori')
        .eq('nama_kategori', kategori!)
        .maybeSingle();

    if (hasil == null) {
      throw Exception(
        'Kategori "$kategori" belum tersedia di database.',
      );
    }

    return (hasil['id_kategori'] as num).toInt();
  }

  // UPLOAD FOTO KE STORAGE
  Future<String?> uploadFoto(int idSiswa) async {
    if (fotoBukti == null) return null;

    final bytes = await fotoBukti!.readAsBytes();

    final namaFile = fotoBukti!.name;
    final ekstensi = namaFile.contains('.')
        ? namaFile.split('.').last.toLowerCase()
        : 'jpg';

    final waktu = DateTime.now().microsecondsSinceEpoch;
    final path = 'bukti/$idSiswa/$waktu.$ekstensi';

    String contentType = 'image/jpeg';

    if (ekstensi == 'png') {
      contentType = 'image/png';
    } else if (ekstensi == 'webp') {
      contentType = 'image/webp';
    }

    await supabase.storage
        .from('bukti-pengaduan')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: contentType,
            upsert: false,
          ),
        );

    return path;
  }

  // KIRIM PENGADUAN KE SUPABASE
  Future<void> kirimPengaduan() async {
    if (sedangMengirim) return;

    if (kategori == null ||
        lokasiController.text.trim().isEmpty ||
        deskripsiController.text.trim().isEmpty ||
        fotoBukti == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Lengkapi semua data dan ambil foto bukti terlebih dahulu ya.',
          ),
        ),
      );
      return;
    }

    setState(() {
      sedangMengirim = true;
    });

    try {
      final idSiswa = await ambilIdSiswa();
      final idKategori = await ambilIdKategori();

      final pathFoto = await uploadFoto(idSiswa);

      final tanggalDatabase =
          '${tanggal.year.toString().padLeft(4, '0')}-'
          '${tanggal.month.toString().padLeft(2, '0')}-'
          '${tanggal.day.toString().padLeft(2, '0')}';

      debugPrint('TANGGAL DIPILIH: $tanggal');
      debugPrint('TANGGAL DIKIRIM: $tanggalDatabase');
      debugPrint('STATUS ANONIM: $kirimAnonim');

      // SIMPAN PENGADUAN
      final hasilPengaduan = await supabase
          .from('pengaduan')
          .insert({
            'id_siswa': idSiswa,
            'id_kategori': idKategori,
            'judul': 'Pengaduan $kategori',
            'tanggal_pengaduan': tanggalDatabase,
            'status_saat_ini': 'Menunggu',
            'lokasi': lokasiController.text.trim(),
            'deskripsi': deskripsiController.text.trim(),
            'foto_bukti': pathFoto,
            'is_anonim': kirimAnonim,
          })
          .select('id_pengaduan')
          .single();

      final idPengaduan =
          (hasilPengaduan['id_pengaduan'] as num).toInt();

      debugPrint('PENGADUAN BERHASIL: $idPengaduan');

      // SIMPAN RIWAYAT
      try {
        await supabase.from('riwayat_pengaduan').insert({
          'id_pengaduan': idPengaduan,
          'status': 'Menunggu',
          'tanggal_pengaduan': DateTime.now().toIso8601String(),
          'catatan': 'Pengaduan berhasil dikirim.',
        });

        debugPrint('RIWAYAT BERHASIL DISIMPAN');
      } catch (e) {
        debugPrint('GAGAL MENYIMPAN RIWAYAT: $e');
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const PengaduanTerkirim(),
        ),
      );
    } catch (e) {
      debugPrint('ERROR KIRIM PENGADUAN: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengirim pengaduan: $e'),
          duration: const Duration(seconds: 8),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          sedangMengirim = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: biru),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Buat Pengaduan',
          style: TextStyle(
            color: biru,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Kategori Pengaduan',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),

              DropdownButtonFormField<String>(
                value: kategori,
                isExpanded: true,
                decoration: InputDecoration(
                  hintText: 'Pilih kategori',
                  filled: true,
                  fillColor: const Color(0xFFF5F8F9),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: const BorderSide(
                      color: Color(0xFFDCE5E8),
                    ),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Fasilitas',
                    child: Text('Fasilitas'),
                  ),
                  DropdownMenuItem(
                    value: 'Kesiswaan',
                    child: Text('Kesiswaan'),
                  ),
                  DropdownMenuItem(
                    value: 'Kurikulum',
                    child: Text('Kurikulum'),
                  ),
                  DropdownMenuItem(
                    value: 'Humas',
                    child: Text('Humas'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    kategori = value;
                  });
                },
              ),

              const SizedBox(height: 12),

              const Text(
                'Lokasi',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),

              TextField(
                controller: lokasiController,
                decoration: InputDecoration(
                  hintText: 'Contoh: Ruang Kelas XI RPL 1',
                  filled: true,
                  fillColor: const Color(0xFFF5F8F9),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: const BorderSide(
                      color: Color(0xFFDCE5E8),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Deskripsi',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),

              TextField(
                controller: deskripsiController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Contoh: Kursi belakang rusak',
                  filled: true,
                  fillColor: const Color(0xFFF5F8F9),
                  contentPadding: const EdgeInsets.all(12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: const BorderSide(
                      color: Color(0xFFDCE5E8),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Tanggal',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),

              InkWell(
                onTap: pilihTanggal,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F8F9),
                    border: Border.all(
                      color: const Color(0xFFDCE5E8),
                    ),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        formatTanggal(tanggal),
                        style: const TextStyle(fontSize: 12),
                      ),
                      Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: biruMuda,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Foto Bukti',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),

              InkWell(
                onTap: ambilFoto,
                borderRadius: BorderRadius.circular(7),
                child: Container(
                  width: double.infinity,
                  height: 130,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F8F9),
                    border: Border.all(
                      color: const Color(0xFFDCE5E8),
                    ),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: fotoBukti == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.camera_alt_outlined,
                              color: biruMuda,
                              size: 28,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Ambil Foto',
                              style: TextStyle(
                                fontSize: 11,
                                color: biru,
                              ),
                            ),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              FutureBuilder(
                                future: fotoBukti!.readAsBytes(),
                                builder: (context, snapshot) {
                                  if (snapshot.hasData) {
                                    return Image.memory(
                                      snapshot.data!,
                                      fit: BoxFit.cover,
                                    );
                                  }

                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                },
                              ),
                              Positioned(
                                right: 8,
                                top: 8,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    onPressed: ambilFoto,
                                    icon: Icon(
                                      Icons.camera_alt,
                                      color: biru,
                                    ),
                                    tooltip: 'Ambil ulang foto',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 14),

              // PILIHAN PENGADUAN ANONIM
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F8F9),
                  border: Border.all(
                    color: const Color(0xFFDCE5E8),
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: biru,
                      value: kirimAnonim,
                      onChanged: sedangMengirim
                          ? null
                          : (value) {
                              setState(() {
                                kirimAnonim = value ?? false;
                              });
                            },
                      title: const Text(
                        'Kirim sebagai Anonim',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                        'Identitas kamu akan disembunyikan dari tampilan Guru/Petugas.',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                    if (kirimAnonim)
                      const Padding(
                        padding: EdgeInsets.only(left: 8, top: 4),
                        child: Text(
                          'Pengaduan tetap menyimpan identitasmu secara pribadi agar Admin dapat melakukan verifikasi.',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton(
                  onPressed: sedangMengirim ? null : kirimPengaduan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: biru,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  child: sedangMengirim
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Kirim Pengaduan',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
