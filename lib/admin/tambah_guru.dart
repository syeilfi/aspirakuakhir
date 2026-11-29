
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TambahGuru extends StatefulWidget {
  final Map<String, String>? dataGuru;

  const TambahGuru({
    super.key,
    this.dataGuru,
  });

  @override
  State<TambahGuru> createState() => _TambahGuruState();
}

class _TambahGuruState extends State<TambahGuru> {
  final Color biru = const Color(0xFF243592);
  final Color biruSimpan = const Color(0xFF3368A0);

  final supabase = Supabase.instance.client;
  final ImagePicker imagePicker = ImagePicker();

  final namaController = TextEditingController();
  final usernameController = TextEditingController();
  final nipController = TextEditingController();
  final kategoriController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Uint8List? fotoDipilih;
  String? namaFileFoto;
  String? pathFotoLama;
  String? urlFotoLama;

  bool sedangMenyimpan = false;
  bool sedangMemuatFoto = false;
  bool passwordTerlihat = false;

  bool get sedangEdit => widget.dataGuru != null;

  @override
  void initState() {
    super.initState();

    if (sedangEdit) {
      namaController.text = widget.dataGuru?['nama'] ?? '';
      usernameController.text = widget.dataGuru?['username'] ?? '';
      nipController.text = widget.dataGuru?['nip'] ?? '';
      kategoriController.text = widget.dataGuru?['kategori'] ?? '';
      emailController.text = widget.dataGuru?['email'] ?? '';

      pathFotoLama = widget.dataGuru?['foto_profil'];

      ambilFotoLama();
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    usernameController.dispose();
    nipController.dispose();
    kategoriController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // MENGAMBIL FOTO PROFIL LAMA
  Future<void> ambilFotoLama() async {
    if (pathFotoLama == null || pathFotoLama!.isEmpty) return;

    setState(() {
      sedangMemuatFoto = true;
    });

    try {
      final url = await supabase.storage
          .from('foto-profil')
          .createSignedUrl(pathFotoLama!, 3600);

      if (!mounted) return;

      setState(() {
        urlFotoLama = url;
        sedangMemuatFoto = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        sedangMemuatFoto = false;
      });
    }
  }

  // POP UP PILIH GALERI ATAU KAMERA
  Future<void> pilihFoto() async {
    final sumber = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 45,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  'Pilih Foto Profil',
                  style: TextStyle(
                    color: biru,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),

                const SizedBox(height: 18),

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

                ListTile(
                  leading: Icon(
                    Icons.camera_alt,
                    color: biru,
                  ),
                  title: const Text('Buka Kamera'),
                  onTap: () {
                    Navigator.pop(context, ImageSource.camera);
                  },
                ),

                const SizedBox(height: 8),

                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (sumber == null) return;

    await ambilFotoDariSumber(sumber);
  }

  // MENGAMBIL FOTO DARI SUMBER YANG DIPILIH
  Future<void> ambilFotoDariSumber(ImageSource sumber) async {
    try {
      final XFile? hasil = await imagePicker.pickImage(
        source: sumber,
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
      return pathFotoLama;
    }

    final namaAsli = namaFileFoto ?? 'foto.jpg';
    final ekstensi = namaAsli.contains('.')
        ? namaAsli.split('.').last.toLowerCase()
        : 'jpg';

    const ekstensiDiizinkan = ['jpg', 'jpeg', 'png', 'webp'];

    if (!ekstensiDiizinkan.contains(ekstensi)) {
      throw Exception('Format foto harus JPG, JPEG, PNG, atau WEBP.');
    }

    final namaFile =
        'petugas_${DateTime.now().millisecondsSinceEpoch}.$ekstensi';

    final path = 'petugas/$namaFile';

    final contentType = switch (ekstensi) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };

    await supabase.storage
        .from('foto-profil')
        .uploadBinary(
          path,
          fotoDipilih!,
          fileOptions: FileOptions(
            contentType: contentType,
            upsert: true,
          ),
        );

    return path;
  }

  // INPUT DATA
  Widget inputData(
    String judul,
    TextEditingController controller, {
    bool password = false,
  }) {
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
          obscureText: password && !passwordTerlihat,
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
            suffixIcon: password
                ? IconButton(
                    icon: Icon(
                      passwordTerlihat
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: biru,
                    ),
                    onPressed: () {
                      setState(() {
                        passwordTerlihat = !passwordTerlihat;
                      });
                    },
                  )
                : null,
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
  Widget bagianFoto() {
    ImageProvider? gambar;

    if (fotoDipilih != null) {
      gambar = MemoryImage(fotoDipilih!);
    } else if (urlFotoLama != null) {
      gambar = NetworkImage(urlFotoLama!);
    }

    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: const Color(0xFFE8EDF5),
                backgroundImage: gambar,
                child: gambar == null
                    ? Icon(
                        Icons.person,
                        size: 55,
                        color: biru,
                      )
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: InkWell(
                  onTap: sedangMenyimpan ? null : pilihFoto,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: biruSimpan,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            fotoDipilih != null
                ? 'Foto baru dipilih'
                : 'Pilih Foto Profil',
            style: TextStyle(
              color: biru,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (sedangMemuatFoto)
            const Padding(
              padding: EdgeInsets.only(top: 5),
              child: SizedBox(
                height: 15,
                width: 15,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // SIMPAN DATA GURU
  Future<void> simpanData() async {
    if (namaController.text.trim().isEmpty ||
        usernameController.text.trim().isEmpty ||
        nipController.text.trim().isEmpty ||
        kategoriController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua data harus diisi!'),
        ),
      );
      return;
    }

    if (!sedangEdit && passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password minimal 6 karakter!'),
        ),
      );
      return;
    }

    setState(() {
      sedangMenyimpan = true;
    });

    try {
      final pathFoto = await uploadFoto();

      late final FunctionResponse response;

      if (sedangEdit) {
        final idPetugas = widget.dataGuru?['id_petugas'];

        if (idPetugas == null || idPetugas.isEmpty) {
          throw Exception('ID guru tidak ditemukan.');
        }

        response = await supabase.functions.invoke(
          'edit-petugas',
          body: {
            'id_petugas': int.parse(idPetugas),
            'nama': namaController.text.trim(),
            'username': usernameController.text.trim(),
            'nip': nipController.text.trim(),
            'kategori': kategoriController.text.trim(),
            'email': emailController.text.trim(),
            'foto_profil': pathFoto,
          },
        );
      } else {
        response = await supabase.functions.invoke(
          'buat-akun',
          body: {
            'role': 'petugas',
            'nama': namaController.text.trim(),
            'username': usernameController.text.trim(),
            'nip': nipController.text.trim(),
            'kategori': kategoriController.text.trim(),
            'email': emailController.text.trim(),
            'password': passwordController.text,
            'foto_profil': pathFoto,
          },
        );
      }

      final berhasil = sedangEdit
          ? response.status == 200
          : response.status == 201;

      if (!berhasil) {
        final data = response.data;
        final pesan = data is Map
            ? data['error']?.toString() ?? 'Gagal menyimpan data guru'
            : 'Gagal menyimpan data guru';

        throw Exception(pesan);
      }

      if (response.data is Map &&
          response.data['success'] == false) {
        throw Exception(
          response.data['error'] ?? 'Gagal menyimpan data guru',
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            sedangEdit
                ? 'Data guru berhasil diperbarui!'
                : 'Akun guru berhasil dibuat!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal: $e'),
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
          sedangEdit ? 'Edit Guru' : 'Tambah Guru',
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
              bagianFoto(),

              inputData('Nama Lengkap', namaController),
              const SizedBox(height: 15),

              inputData('Username', usernameController),
              const SizedBox(height: 15),

              inputData('NIP', nipController),
              const SizedBox(height: 15),

              inputData('Kategori', kategoriController),
              const SizedBox(height: 15),

              inputData('Email', emailController),

              if (!sedangEdit) ...[
                const SizedBox(height: 15),
                inputData(
                  'Password Awal',
                  passwordController,
                  password: true,
                ),
                const SizedBox(height: 7),
                const Text(
                  'Password minimal 6 karakter. Berikan password ini kepada guru untuk login.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ],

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
                          width: 20,
                          height: 20,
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
