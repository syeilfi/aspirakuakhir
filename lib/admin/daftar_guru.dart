
import 'package:flutter/material.dart';
import 'tambah_guru.dart';

class DaftarGuru extends StatefulWidget {
  const DaftarGuru({super.key});

  @override
  State<DaftarGuru> createState() => _DaftarGuruState();
}

class _DaftarGuruState extends State<DaftarGuru> {
  final Color biru = const Color(0xFF243592);

  final TextEditingController pencarianController =
      TextEditingController();

  final List<Map<String, String>> dataGuru = [
    {
      'nama': 'Bapak Ahmad',
      'nip': '1987654321',
      'kategori': 'Sapras',
      'username': '',
      'email': '',
    },
    {
      'nama': 'Ibu Siti',
      'nip': '1987654322',
      'kategori': 'Guru BK',
      'username': '',
      'email': '',
    },
    {
      'nama': 'Bapak Budi',
      'nip': '1987654323',
      'kategori': 'Waka Kurikulum',
      'username': '',
      'email': '',
    },
    {
      'nama': 'Ibu Dina',
      'nip': '1987654324',
      'kategori': 'Petugas Kebersihan',
      'username': '',
      'email': '',
    },
  ];

  @override
  void dispose() {
    pencarianController.dispose();
    super.dispose();
  }

  List<Map<String, String>> get guruTerfilter {
    return dataGuru.where((guru) {
      return guru['nama']!
          .toLowerCase()
          .contains(pencarianController.text.toLowerCase());
    }).toList();
  }

  // TAMBAH GURU
  Future<void> bukaTambahGuru() async {
    final hasil = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => const TambahGuru(),
      ),
    );

    if (hasil != null) {
      setState(() {
        dataGuru.add(hasil);
      });
    }
  }

  // EDIT GURU
  Future<void> bukaEditGuru(Map<String, String> guru) async {
    final hasil = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => TambahGuru(dataGuru: guru),
      ),
    );

    if (hasil != null) {
      setState(() {
        final index = dataGuru.indexOf(guru);
        if (index != -1) {
          dataGuru[index] = hasil;
        }
      });
    }
  }

  // HAPUS GURU
  void hapusGuru(Map<String, String> guru) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Guru'),
        content: Text(
          'Apakah kamu yakin ingin menghapus ${guru['nama']}?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('BATAL'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                dataGuru.remove(guru);
              });

              Navigator.pop(dialogContext);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data guru berhasil dihapus!'),
                ),
              );
            },
            child: const Text(
              'HAPUS',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  // KARTU GURU
  Widget kartuGuru(Map<String, String> guru) {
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
                  guru['nama']!,
                  style: TextStyle(
                    color: biru,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'NIP: ${guru['nip']}',
                  style: const TextStyle(
                    color: Color(0xFF505050),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Kategori: ${guru['kategori']}',
                  style: const TextStyle(
                    color: Color(0xFF505050),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () => bukaEditGuru(guru),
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
                onTap: () => hapusGuru(guru),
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
          'Data Guru',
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
                        hintText: 'Cari guru...',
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
                    onPressed: bukaTambahGuru,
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
                          'Tambah Guru',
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
              child: guruTerfilter.isEmpty
                  ? const Center(
                      child: Text('Guru tidak ditemukan'),
                    )
                  : ListView.builder(
                      itemCount: guruTerfilter.length,
                      itemBuilder: (context, index) {
                        return kartuGuru(guruTerfilter[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
