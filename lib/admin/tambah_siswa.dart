
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TambahSiswa extends StatefulWidget {
  final Map<String, String>? dataSiswa;

  const TambahSiswa({super.key, this.dataSiswa});

  @override
  State<TambahSiswa> createState() => _TambahSiswaState();
}

class _TambahSiswaState extends State<TambahSiswa> {
  final Color biru = const Color(0xFF243592);
  final Color biruSimpan = const Color(0xFF3368A0);

  final supabase = Supabase.instance.client;
  final ImagePicker imagePicker = ImagePicker();

  final TextEditingController namaController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController nisnController = TextEditingController();
  final TextEditingController kelasController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  List<Map<String, dynamic>> daftarKelas = [];
  int? idKelasDipilih;

  bool sedangMemuatKelas = true;
  bool sedangMenyimpan = false;
  bool sedangMemuatFoto = false;

  String? errorKelas;
  String? fotoProfilPath;
  String? urlFotoProfil;
  String? namaFileFoto;

  Uint8List? fotoDipilih;

  bool get sedangEdit => widget.dataSiswa != null;

  @override
  void initState() {
    super.initState();

    if (sedangEdit) {
      namaController.text = widget.dataSiswa!['nama'] ?? '';
      usernameController.text = widget.dataSiswa!['username'] ?? '';
      nisnController.text = widget.dataSiswa!['nisn'] ?? '';
      kelasController.text = widget.dataSiswa!['kelas'] ?? '';
      emailController.text = widget.dataSiswa!['email'] ?? '';

      fotoProfilPath = widget.dataSiswa!['foto_profil'];
    }

    ambilDaftarKelas();

    if (sedangEdit) {
      ambilFotoLama();
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    usernameController.dispose();
    nisnController.dispose();
    kelasController.dispose();
    emailController.dispose();
    super.dispose();
  }

  // MENGAMBIL FOTO PROFIL SISWA YANG SUDAH ADA
  Future<void> ambilFotoLama() async {
    try {
      if (fotoProfilPath == null || fotoProfilPath!.isEmpty) {
        final idSiswa = int.tryParse(
          widget.dataSiswa!['id_siswa'] ?? '',
        );

        if (idSiswa != null) {
          final data = await supabase
              .from('siswa')
              .select('foto_profil')
              .eq('id_siswa', idSiswa)
              .maybeSingle();

          fotoProfilPath = data?['foto_profil']?.toString();
        }
      }

      if (fotoProfilPath != null && fotoProfilPath!.isNotEmpty) {
        final url = await supabase.storage
            .from('foto-profil')
            .createSignedUrl(fotoProfilPath!, 3600);

        if (!mounted) return;

        setState(() {
          urlFotoProfil = url;
        });
      }
    } catch (e) {
      debugPrint('Gagal mengambil foto siswa: $e');
    }
  }

  // POP-UP PILIH KAMERA ATAU GALERI
  Future<void> tampilkanPilihanFoto() async {
    final pilihan = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(18),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Ubah Foto Profil',
                  style: TextStyle(
                    color: biru,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                ListTile(
                  leading: Icon(
                    Icons.camera_alt,
                    color: biru,
                  ),
                  title: const Text('Ambil dari Kamera'),
                  onTap: () {
                    Navigator.pop(context, ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: Icon(
                    Icons.photo_library,
                    color: biru,
                  ),
                  title: const Text('Pilih dari Galeri'),
                  onTap: () {
                    Navigator.pop(context, ImageSource.gallery);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );

    if (pilihan == null) return;

    await pilihFoto(pilihan);
  }

  // MEMILIH FOTO
  Future<void> pilihFoto(ImageSource source) async {
    try {
      final XFile? hasil = await imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1200,
      );

      if (hasil == null) return;

      final bytes = await hasil.readAsBytes();

      if (!mounted) return;

      setState(() {
        fotoDipilih = bytes;
        namaFileFoto = hasil.name;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // UPLOAD FOTO KE SUPABASE STORAGE
  Future<String?> uploadFoto() async {
    if (fotoDipilih == null) {
      return fotoProfilPath;
    }

    final namaAsli = namaFileFoto ?? 'foto.jpg';
    final ekstensi = namaAsli.contains('.')
        ? namaAsli.split('.').last.toLowerCase()
        : 'jpg';

    final timestamp = DateTime.now().millisecondsSinceEpoch;

    final path = 'siswa/siswa_$timestamp.$ekstensi';

    String contentType = 'image/jpeg';

    if (ekstensi == 'png') {
      contentType = 'image/png';
    } else if (ekstensi == 'webp') {
      contentType = 'image/webp';
    }

    await supabase.storage.from('foto-profil').uploadBinary(
      path,
      fotoDipilih!,
      fileOptions: FileOptions(
        contentType: contentType,
        upsert: true,
      ),
    );

    return path;
  }

  // MENGAMBIL DAFTAR KELAS
  Future<void> ambilDaftarKelas() async {
    try {
      final hasil = await supabase
          .from('kelas')
          .select('''
            id_kelas,
            nama_kelas,
            tingkat,
            id_jurusan,
            jurusan (
              nama_jurusan
            )
          ''')
          .order('tingkat')
          .order('id_jurusan')
          .order('nama_kelas');

      final kelas = List<Map<String, dynamic>>.from(hasil);

      int? kelasAwal;

      if (sedangEdit) {
        kelasAwal = int.tryParse(
          widget.dataSiswa!['id_kelas'] ?? '',
        );
      }

      if (!mounted) return;

      setState(() {
        daftarKelas = kelas;
        sedangMemuatKelas = false;
        errorKelas = null;

        if (kelasAwal != null &&
            kelas.any(
              (item) => (item['id_kelas'] as num).toInt() == kelasAwal,
            )) {
          idKelasDipilih = kelasAwal;
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        sedangMemuatKelas = false;
        errorKelas = e.toString();
      });
    }
  }

  // INPUT DATA
  Widget inputData(
    String judul,
    TextEditingController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          judul,
          style: TextStyle(
            color: biru,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Masukkan $judul',
            hintStyle: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: Color(0xFFD5DCE5),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // TAMPILAN FOTO PROFIL
  Widget fotoProfil() {
    ImageProvider? image;

    if (fotoDipilih != null) {
      image = MemoryImage(fotoDipilih!);
    } else if (urlFotoProfil != null) {
      image = NetworkImage(urlFotoProfil!);
    }

    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 45,
                backgroundColor: const Color(0xFFE8EDF5),
                backgroundImage: image,
                child: image == null
                    ? Icon(
                        Icons.person,
                        size: 52,
                        color: biru,
                      )
                    : null,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Material(
                  color: biruSimpan,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: sedangMenyimpan
                        ? null
                        : tampilkanPilihanFoto,
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.camera_alt,
                        size: 17,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Foto Profil Siswa',
            style: TextStyle(
              color: biru,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // DROPDOWN KELAS
  Widget pilihanKelas() {
    if (sedangMemuatKelas) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (errorKelas != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gagal mengambil daftar kelas',
            style: TextStyle(color: Colors.red),
          ),
          TextButton(
            onPressed: ambilDaftarKelas,
            child: const Text('Coba Lagi'),
          ),
        ],
      );
    }

    if (daftarKelas.isEmpty) {
      return const Text('Belum ada data kelas di Supabase.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kelas',
          style: TextStyle(
            color: biru,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 7),
        DropdownButtonFormField<int>(
          value: idKelasDipilih,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: 'Pilih Kelas',
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: Color(0xFFD5DCE5),
              ),
            ),
          ),
          items: daftarKelas.map((kelas) {
            final id = (kelas['id_kelas'] as num).toInt();

            final tingkat = kelas['tingkat']?.toString() ?? '';
            final namaKelas = kelas['nama_kelas']?.toString() ?? '';

            final dataJurusan = kelas['jurusan'];

            final namaJurusan = dataJurusan is Map
                ? dataJurusan['nama_jurusan']?.toString() ?? ''
                : '';

            return DropdownMenuItem<int>(
              value: id,
              child: Text(
                '$tingkat $namaJurusan $namaKelas',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              idKelasDipilih = value;
            });
          },
        ),
      ],
    );
  }

  // SIMPAN DATA SISWA
  Future<void> simpanData() async {
    if (namaController.text.trim().isEmpty ||
        usernameController.text.trim().isEmpty ||
        nisnController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua data harus diisi!'),
        ),
      );
      return;
    }

    if (idKelasDipilih == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih kelas terlebih dahulu!'),
        ),
      );
      return;
    }

    setState(() {
      sedangMenyimpan = true;
    });

    try {
      // Upload foto jika Admin memilih foto baru
      final pathFoto = await uploadFoto();

      if (sedangEdit) {
        final idSiswa = int.tryParse(
          widget.dataSiswa!['id_siswa'] ?? '',
        );

        if (idSiswa == null) {
          throw Exception('ID siswa tidak ditemukan.');
        }

        final hasil = await supabase.functions.invoke(
          'edit-siswa',
          body: {
            'id_siswa': idSiswa,
            'nama': namaController.text.trim(),
            'username': usernameController.text.trim(),
            'nisn': nisnController.text.trim(),
            'email': emailController.text.trim(),
            'id_kelas': idKelasDipilih,
            'foto_profil': pathFoto,
          },
        );

        if (hasil.status < 200 || hasil.status >= 300) {
          throw Exception(hasil.data.toString());
        }

        if (hasil.data is Map &&
            hasil.data['success'] != true) {
          throw Exception(
            hasil.data['error'] ?? 'Gagal mengedit siswa.',
          );
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data siswa berhasil diperbarui!'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      } else {
        final hasil = await supabase.functions.invoke(
          'buat-akun',
          body: {
            'role': 'siswa',
            'nama': namaController.text.trim(),
            'username': usernameController.text.trim(),
            'nisn': nisnController.text.trim(),
            'email': emailController.text.trim(),
            'id_kelas': idKelasDipilih,
            'foto_profil': pathFoto,
          },
        );

        if (hasil.status < 200 || hasil.status >= 300) {
          throw Exception(hasil.data.toString());
        }

        if (hasil.data is Map &&
            hasil.data['success'] != true) {
          throw Exception(
            hasil.data['error'] ?? 'Gagal membuat akun siswa.',
          );
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Akun dan data siswa berhasil dibuat!'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan data siswa: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          sedangMenyimpan = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7F8),
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: biru),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          sedangEdit ? 'Edit Siswa' : 'Tambah Siswa',
          style: TextStyle(
            color: biru,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              fotoProfil(),
              inputData('Nama Lengkap', namaController),
              const SizedBox(height: 15),
              inputData('Username', usernameController),
              const SizedBox(height: 15),
              inputData('NISN', nisnController),
              const SizedBox(height: 15),
              pilihanKelas(),
              const SizedBox(height: 15),
              inputData('Email', emailController),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: sedangMenyimpan ? null : simpanData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: biruSimpan,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: sedangMenyimpan
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          sedangEdit
                              ? 'SIMPAN PERUBAHAN'
                              : 'SIMPAN',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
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
