
import 'package:flutter/material.dart';
import 'pengaduan_terkirim.dart';
import 'pengaduan_terkirim.dart';

class BuatPengaduan extends StatefulWidget {
  const BuatPengaduan({super.key});

  @override
  State<BuatPengaduan> createState() => _BuatPengaduanState();
}

class _BuatPengaduanState extends State<BuatPengaduan> {
  final lokasiController = TextEditingController();
  final deskripsiController = TextEditingController();

  String? kategori;
  DateTime tanggal = DateTime.now();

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

    if (hasil != null) {
      setState(() {
        tanggal = hasil;
      });
    }
  }

  void kirimPengaduan() {
  if (kategori == null ||
      lokasiController.text.trim().isEmpty ||
      deskripsiController.text.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Lengkapi kategori, lokasi, dan deskripsi dulu ya.'),
      ),
    );
    return;
  }

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const PengaduanTerkirim(),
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
              const Text('Kategori Pengaduan',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: kategori,
                isExpanded: true,
                decoration: InputDecoration(
                  hintText: 'Pilih kategori',
                  filled: true,
                  fillColor: const Color(0xFFF5F8F9),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: const BorderSide(color: Color(0xFFDCE5E8)),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'Fasilitas', child: Text('Fasilitas')),
                  DropdownMenuItem(value: 'Kesiswaan', child: Text('Kesiswaan')),
                  DropdownMenuItem(value: 'Kurikulum', child: Text('Kurikulum')),
                  DropdownMenuItem(value: 'Kebersihan', child: Text('Kebersihan')),
                ],
                onChanged: (value) => setState(() => kategori = value),
              ),

              const SizedBox(height: 12),
              const Text('Lokasi',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextField(
                controller: lokasiController,
                decoration: InputDecoration(
                  hintText: 'Contoh: Ruang Kelas XI RPL 1',
                  filled: true,
                  fillColor: const Color(0xFFF5F8F9),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(7),
                    borderSide: const BorderSide(color: Color(0xFFDCE5E8)),
                  ),
                ),
              ),

              const SizedBox(height: 12),
              const Text('Deskripsi',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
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
                    borderSide: const BorderSide(color: Color(0xFFDCE5E8)),
                  ),
                ),
              ),

              const SizedBox(height: 12),
              const Text('Tanggal',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              InkWell(
                onTap: pilihTanggal,
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F8F9),
                    border: Border.all(color: const Color(0xFFDCE5E8)),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(formatTanggal(tanggal),
                          style: const TextStyle(fontSize: 12)),
                      Icon(Icons.calendar_today, size: 16, color: biruMuda),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),
              const Text('Foto Bukti',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                height: 75,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F8F9),
                  border: Border.all(color: const Color(0xFFDCE5E8)),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.camera_alt_outlined, color: biruMuda, size: 22),
                    const SizedBox(height: 4),
                    Text('Pilih Foto',
                        style: TextStyle(fontSize: 11, color: biru)),
                  ],
                ),
              ),

              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton(
                  onPressed: kirimPengaduan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: biru,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  child: const Text(
                    'Kirim Pengaduan',
                    style: TextStyle(color: Colors.white, fontSize: 12),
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
