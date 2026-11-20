
import 'package:flutter/material.dart';

class TambahSiswa extends StatefulWidget {
  final Map<String, String>? dataSiswa;

  const TambahSiswa({super.key, this.dataSiswa});

  @override
  State<TambahSiswa> createState() => _TambahSiswaState();
}

class _TambahSiswaState extends State<TambahSiswa> {
  final Color biru = const Color(0xFF243592);
  final Color biruSimpan = const Color(0xFF3368A0);

  final TextEditingController namaController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController nisnController = TextEditingController();
  final TextEditingController kelasController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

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

  Widget inputData(String judul, TextEditingController controller) {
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

  void simpanData() {
    if (namaController.text.trim().isEmpty ||
        usernameController.text.trim().isEmpty ||
        nisnController.text.trim().isEmpty ||
        kelasController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua data harus diisi!'),
        ),
      );
      return;
    }

    final Map<String, String> hasil = {
      'nama': namaController.text.trim(),
      'username': usernameController.text.trim(),
      'nisn': nisnController.text.trim(),
      'kelas': kelasController.text.trim(),
      'email': emailController.text.trim(),
    };

    Navigator.pop(context, hasil);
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
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 42,
                      backgroundColor: const Color(0xFFE8EDF5),
                      child: Icon(
                        Icons.person,
                        size: 50,
                        color: biru,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              inputData('Nama Lengkap', namaController),
              const SizedBox(height: 15),
              inputData('Username', usernameController),
              const SizedBox(height: 15),
              inputData('NISN', nisnController),
              const SizedBox(height: 15),
              inputData('Kelas', kelasController),
              const SizedBox(height: 15),
              inputData('Email', emailController),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: simpanData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: biruSimpan,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    sedangEdit ? 'SIMPAN PERUBAHAN' : 'SIMPAN',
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
