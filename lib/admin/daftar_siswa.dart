
import 'package:flutter/material.dart';
import 'tambah_siswa.dart';

class DaftarSiswa extends StatefulWidget {
  const DaftarSiswa({super.key});

  @override
  State<DaftarSiswa> createState() => _DaftarSiswaState();
}

class _DaftarSiswaState extends State<DaftarSiswa> {
  final Color biru = const Color(0xFF243592);
  final TextEditingController pencarianController =
      TextEditingController();

  final List<Map<String, String>> dataSiswa = [
    {
      'nama': 'Ahmad Rizky',
      'username': '',
      'nisn': '1234567890',
      'kelas': 'XI RPL 1',
      'email': '',
    },
    {
      'nama': 'Siti Aulia',
      'username': '',
      'nisn': '1234567891',
      'kelas': 'XI RPL 2',
      'email': '',
    },
    {
      'nama': 'Budi Santoso',
      'username': '',
      'nisn': '1234567892',
      'kelas': 'X TKJ 1',
      'email': '',
    },
    {
      'nama': 'Dina Putri',
      'username': '',
      'nisn': '1234567893',
      'kelas': 'X RPL 1',
      'email': '',
    },
  ];

  @override
  void dispose() {
    pencarianController.dispose();
    super.dispose();
  }

  List<Map<String, String>> get siswaTerfilter {
    return dataSiswa.where((siswa) {
      return siswa['nama']!
          .toLowerCase()
          .contains(pencarianController.text.toLowerCase());
    }).toList();
  }

  // TAMBAH SISWA
  Future<void> bukaTambahSiswa() async {
    final hasil = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => const TambahSiswa(),
      ),
    );

    if (!mounted) return;

    if (hasil != null) {
      setState(() {
        dataSiswa.add(hasil);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data siswa berhasil ditambahkan!'),
        ),
      );
    }
  }

  // EDIT SISWA
  Future<void> bukaEditSiswa(Map<String, String> siswa) async {
    final hasil = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => TambahSiswa(
          dataSiswa: siswa,
        ),
      ),
    );

    if (!mounted) return;

    if (hasil != null) {
      setState(() {
        final index = dataSiswa.indexOf(siswa);

        if (index != -1) {
          dataSiswa[index] = hasil;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data siswa berhasil diperbarui!'),
        ),
      );
    }
  }

  // HAPUS SISWA
  void hapusSiswa(Map<String, String> siswa) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Text(
          'Hapus Data Siswa',
          style: TextStyle(
            color: biru,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Apakah kamu yakin ingin menghapus data ${siswa['nama']}?',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text(
              'BATAL',
              style: TextStyle(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                dataSiswa.remove(siswa);
              });

              Navigator.pop(dialogContext);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data siswa berhasil dihapus!'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'HAPUS',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // KARTU SISWA
  Widget kartuSiswa(Map<String, String> siswa) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x33C8DFDB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 27,
            backgroundColor: const Color(0xFFE8EDF5),
            child: Icon(
              Icons.person,
              color: biru,
              size: 32,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  siswa['nama']!,
                  style: TextStyle(
                    color: biru,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'NISN: ${siswa['nisn']}',
                  style: const TextStyle(
                    color: Color(0xFF505050),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Kelas: ${siswa['kelas']}',
                  style: const TextStyle(
                    color: Color(0xFF505050),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          // TOMBOL EDIT DAN HAPUS
          Row(
            children: [
              InkWell(
                onTap: () => bukaEditSiswa(siswa),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0x8066A3BF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.edit,
                    color: biru,
                    size: 20,
                  ),
                ),
              ),

              const SizedBox(width: 7),

              InkWell(
                onTap: () => hapusSiswa(siswa),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE0E0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.delete,
                    color: Colors.red,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F8),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7F8),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: biru,
          ),
        ),
        title: Text(
          'Data Siswa',
          style: TextStyle(
            color: biru,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 45,
                    decoration: BoxDecoration(
                      color: const Color(0x33C8DFDB),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: TextField(
                      controller: pencarianController,
                      onChanged: (value) {
                        setState(() {});
                      },
                      decoration: const InputDecoration(
                        hintText: 'Cari siswa...',
                        hintStyle: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Color(0xFF243592),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 9),

                SizedBox(
                  height: 45,
                  child: ElevatedButton(
                    onPressed: bukaTambahSiswa,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0x8066A3BF),
                      foregroundColor: biru,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.add, size: 18),
                        SizedBox(width: 3),
                        Text(
                          'Tambah Siswa',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Expanded(
              child: siswaTerfilter.isEmpty
                  ? const Center(
                      child: Text('Siswa tidak ditemukan'),
                    )
                  : ListView.builder(
                      itemCount: siswaTerfilter.length,
                      itemBuilder: (context, index) {
                        return kartuSiswa(
                          siswaTerfilter[index],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
