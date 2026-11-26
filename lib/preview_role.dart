
import 'package:flutter/material.dart';
import 'siswa/dashboard_siswa.dart';
import 'admin/dashboard_admin.dart';
import 'guru/dashboard_guru.dart';

class PreviewRole extends StatelessWidget {
  const PreviewRole({super.key});

  final Color biru = const Color(0xFF293B95);
  final Color biruMuda = const Color(0xFF65A9C3);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.campaign_rounded,
                size: 75,
                color: biru,
              ),

              const SizedBox(height: 12),

              Text(
                'ASPIRAKU',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: biru,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Pilih Dashboard untuk Preview',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 35),

              tombolRole(
                context,
                'Siswa',
                Icons.school_rounded,
                true,
              ),

              tombolRole(
                context,
                'Guru',
                Icons.person_rounded,
                false,
              ),

              tombolRole(
                context,
                'Admin',
                Icons.admin_panel_settings_rounded,
                false,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget tombolRole(
    BuildContext context,
    String nama,
    IconData icon,
    bool tersedia,
  ) {
    return Container(
      width: double.infinity,
      height: 58,
      margin: const EdgeInsets.only(bottom: 14),
      child: ElevatedButton.icon(
      onPressed: () {
  if (nama == 'Siswa') {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DashboardSiswa(),
      ),
    );
  } else if (nama == 'Guru') {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DashboardGuru(),
      ),
    );
  } else if (nama == 'Admin') {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DashboardAdmin(),
      ),
    );
  }
},
        icon: Icon(icon),
        label: Text(
          nama,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: biru,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
