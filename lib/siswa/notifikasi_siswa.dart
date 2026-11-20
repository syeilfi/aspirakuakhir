
import 'package:flutter/material.dart';

class NotifikasiSiswa extends StatelessWidget {
  const NotifikasiSiswa({super.key});

  @override
  Widget build(BuildContext context) {
    const Color biru = Color(0xFF35699F);
    const Color biruMuda = Color(0xFF65A9C3);

    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            color: biru,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: biru,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          kartuNotifikasi(
            icon: Icons.sync,
            judul: 'Status Berubah',
            deskripsi:
                'Pengaduan kamu sedang diproses oleh petugas.',
            waktu: '10 menit yang lalu',
            warna: Colors.orange,
          ),

          kartuNotifikasi(
            icon: Icons.check_circle_outline,
            judul: 'Pengaduan Selesai',
            deskripsi:
                'Pengaduan kamu telah selesai ditangani.',
            waktu: '1 jam yang lalu',
            warna: Colors.green,
          ),

          kartuNotifikasi(
            icon: Icons.notifications_active_outlined,
            judul: 'Pengaduan Diterima',
            deskripsi:
                'Pengaduan kamu berhasil dikirim.',
            waktu: 'Kemarin',
            warna: biruMuda,
          ),
        ],
      ),
    );
  }

  Widget kartuNotifikasi({
    required IconData icon,
    required String judul,
    required String deskripsi,
    required String waktu,
    required Color warna,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F9FC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE1ECF3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: warna,
            size: 28,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF35699F),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  deskripsi,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black87,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  waktu,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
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
