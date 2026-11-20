
import 'package:flutter/material.dart';
import '../screens/siswa/konfirmasi_logout.dart';

class ProfilSiswa extends StatelessWidget {
  const ProfilSiswa({super.key});

  final Color biru = const Color(0xFF293B95);
  final Color biruMuda = const Color(0xFF65A9C3);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // JUDUL
              Text(
                'Profil Saya',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: biru,
                ),
              ),

              const SizedBox(height: 25),

              // FOTO DAN NAMA SISWA
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: const Color(0xFFDCEEF3),
                      child: Icon(
                        Icons.person,
                        size: 55,
                        color: biru,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Adinda Azahrah',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: biru,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Siswa',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // INFORMASI AKUN
              Text(
                'Informasi Akun',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: biru,
                ),
              ),

              const SizedBox(height: 15),

              informasiProfil(
                Icons.badge_outlined,
                'ID Siswa',
                '123456',
              ),

              informasiProfil(
                Icons.person_outline,
                'Username',
                'adinda.azahrah',
              ),

              informasiProfil(
                Icons.credit_card_outlined,
                'NISN',
                '1234567890',
              ),

              informasiProfil(
                Icons.school_outlined,
                'Kelas',
                'XII RPL B',
              ),

              informasiProfil(
                Icons.email_outlined,
                'Email',
                'adinda@gmail.com',
              ),

              const SizedBox(height: 30),

              // TOMBOL LOGOUT
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const KonfirmasiLogout(),
                      ),
                    );
                  },

                  icon: const Icon(
                    Icons.logout,
                    color: Colors.white,
                  ),

                  label: const Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF293B95),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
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

  // WIDGET INFORMASI PROFIL
  Widget informasiProfil(
    IconData icon,
    String judul,
    String isi,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: const Color(0xFFF3F8F8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFDCE5E5),
        ),
      ),

      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF65A9C3),
            size: 22,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  isi,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF293B95),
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
