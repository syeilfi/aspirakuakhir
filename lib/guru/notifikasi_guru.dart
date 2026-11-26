import 'dart:math' as math;

import 'package:aspiraku/admin/daftar_guru.dart';
import 'package:flutter/material.dart';

import 'daftar_tugas.dart';
import 'detail_laporan.dart';
import 'profil_guru.dart';

// ======================================================================
// DATA NOTIFIKASI
// ======================================================================

enum JenisNotif { tugasBaru, status }

class NotifItem {
  final String judul;
  final String pesan;
  final String waktu;
  final JenisNotif jenis;

  /// Data pengaduan yang dibuka saat notifikasi ditekan
  final Pengaduan pengaduan;

  const NotifItem({
    required this.judul,
    required this.pesan,
    required this.waktu,
    required this.jenis,
    required this.pengaduan,
  });
}

/// Penyimpanan notifikasi (sementara di memori).
/// Halaman lain bisa menambah notifikasi, dan halaman notifikasi
/// otomatis ikut ter-update. Nanti ganti dengan data dari database/API.
class NotifikasiGuru {
  static final ValueNotifier<List<NotifItem>> items =
      ValueNotifier<List<NotifItem>>(_buatContoh());

  /// Dipanggil saat petugas menyimpan status "Selesai"
  /// -> muncul di notifikasi (filter "Status") paling atas.
  static void tambahStatusSelesai(Pengaduan p) {
    final selesai = p.copyWith(status: StatusPengaduan.selesai);

    final daftar = List<NotifItem>.from(items.value);
    // hindari dobel untuk pengaduan yang sama
    daftar.removeWhere((e) =>
        e.jenis == JenisNotif.status &&
        e.pengaduan.judul == p.judul &&
        e.pengaduan.tanggal == p.tanggal &&
        e.pengaduan.pengirim == p.pengirim);

    daftar.insert(
      0,
      NotifItem(
        judul: 'Status Selesai',
        pesan: 'Pengaduan telah diselesaikan\n${p.judul}',
        waktu: _fmtWaktu(DateTime.now()),
        jenis: JenisNotif.status,
        pengaduan: selesai,
      ),
    );
    items.value = daftar;
  }

  // ---------- data contoh ----------
  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String _dua(int n) => n.toString().padLeft(2, '0');

  static String _fmtTanggal(DateTime d) =>
      '${_dua(d.day)} ${_bulan[d.month - 1]} ${d.year}';

  static String _fmtWaktu(DateTime d) =>
      '${_fmtTanggal(d)}, ${_dua(d.hour)}:${_dua(d.minute)}';

  static List<NotifItem> _buatContoh() {
    const barang = ['Meja', 'Kursi', 'Kipas'];
    const jenis = [JenisBarang.meja, JenisBarang.kursi, JenisBarang.kipas];
    const deskripsi = [
      'Meja rusak, bagian kaki goyang\ndan tidak stabil saat dipakai\nbelajar',
      'Kursi rusak, sandaran patah\nsehingga tidak nyaman untuk\ndiduduki',
      'Kipas rusak mulai 2 hari yang lalu.\nMohon segera diperbarui karena\nsangat panas saat pembelajaran',
    ];
    const kelas = [
      'XII-Rpl B', 'X-Tkj A', 'XII-Metro A', 'XI-Akl 1',
      'XI-Tkr 2', 'X-Mm 1', 'XII-Tkj C', 'XI-Rpl A',
    ];
    const pengirim = [
      'Galang Atmaja', 'Adinda Azahra', 'Rizky Pratama', 'Nabila Putri',
      'Fajar Ramadhan', 'Salsabila Nur', 'Dimas Saputra', 'Aulia Rahma',
    ];

    final dasar = DateTime(2026, 10, 7, 12, 30);
    final hasil = <NotifItem>[];

    for (int i = 0; i < 26; i++) {
      final b = i % 3;
      final namaBarang = '${barang[b]} Kelas ${kelas[(i * 3) % kelas.length]}';
      final siswa = i == 0 ? 'Galang Atmaja' : pengirim[(i * 5) % pengirim.length];
      final waktu = dasar.subtract(Duration(hours: i * 11 + (i * 7) % 5));
      final tugasBaru = i % 2 == 0;

      final pengaduan = Pengaduan(
        namaBarang: namaBarang,
        kondisi: 'Rusak',
        kategori: 'Fasilitas',
        tanggal: _fmtTanggal(waktu.subtract(const Duration(days: 1))),
        jenis: jenis[b],
        status: tugasBaru
            ? StatusPengaduan.ditugaskan
            : StatusPengaduan.selesai,
        deskripsi: deskripsi[b],
        pengirim: siswa,
      );

      hasil.add(
        NotifItem(
          judul: tugasBaru ? 'Tugas Baru' : 'Status Selesai',
          pesan: tugasBaru
              ? 'Anda ditugaskan untuk menangani pengaduan\n$siswa'
              : 'Pengaduan telah diselesaikan\n${pengaduan.judul}',
          waktu: _fmtWaktu(waktu),
          jenis: tugasBaru ? JenisNotif.tugasBaru : JenisNotif.status,
          pengaduan: pengaduan,
        ),
      );
    }
    return hasil;
  }
}

// ======================================================================
// HALAMAN NOTIFIKASI
// ======================================================================

/// Halaman Notifikasi (Petugas)
class PetugasNotifikasiPage extends StatefulWidget {
  const PetugasNotifikasiPage({super.key});

  @override
  State<PetugasNotifikasiPage> createState() => _PetugasNotifikasiPageState();
}

class _PetugasNotifikasiPageState extends State<PetugasNotifikasiPage> {
  // ====== WARNA ======
  static const Color navy = Color(0xFF243A9B);
  static const Color glyphNavy = Color(0xFF1F3A8F);
  static const Color blueIcon = Color(0xFF2F63A0);
  static const Color navInactive = Color(0xFF5FA3C7);

  static const Color chipActiveBg = Color(0xFF5B86B5);
  static const Color chipActiveBorder = Color(0xFF3368A0);
  static const Color chipInactiveBg = Color(0xFFF1F8F7);
  static const Color chipInactiveBorder = Color(0xFFD3E8E4);
  static const Color chipInactiveText = Color(0xFFBFDFD9);

  static const Color cardBg = Color(0xFFF3F8F8);
  static const Color cardBorder = Color(0xFFBCCFCF);
  static const Color iconCircle = Color(0xFFB0CFDF);

  int _selectedFilter = 0;
  static const _filters = ['Semua', 'Tugas Baru', 'Status'];
  static const _filterWidths = [67.0, 118.0, 68.0];

  // Pagination
  static const int _perPage = 6;
  int _page = 1;

  @override
  void initState() {
    super.initState();
    NotifikasiGuru.items.addListener(_onDataBerubah);
  }

  @override
  void dispose() {
    NotifikasiGuru.items.removeListener(_onDataBerubah);
    super.dispose();
  }

  void _onDataBerubah() {
    if (mounted) setState(() {});
  }

  List<NotifItem> get _filtered {
    final semua = NotifikasiGuru.items.value;
    switch (_selectedFilter) {
      case 1:
        return semua.where((e) => e.jenis == JenisNotif.tugasBaru).toList();
      case 2:
        return semua.where((e) => e.jenis == JenisNotif.status).toList();
      default:
        return semua;
    }
  }

  void _bukaDetail(NotifItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailLaporan(data: item.pengaduan),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _filtered;
    final totalPages = math.max(1, (list.length / _perPage).ceil());
    if (_page > totalPages) _page = totalPages;
    final start = (_page - 1) * _perPage;
    final pageItems =
        list.sublist(start, math.min(list.length, start + _perPage));

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            const Padding(
              padding: EdgeInsets.only(left: 36),
              child: Text(
                'Notifikasi',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: navy,
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildFilters(),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 33),
                itemCount: pageItems.length,
                separatorBuilder: (_, __) => const SizedBox(height: 6),
                itemBuilder: (_, i) => _buildItem(pageItems[i]),
              ),
            ),
            _buildPagination(totalPages),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ================= FILTER CHIPS =================
  Widget _buildFilters() {
    const gaps = [22.0, 19.0, 0.0];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 36, right: 20),
      child: Row(
        children: List.generate(_filters.length, (i) {
          final active = i == _selectedFilter;
          return Padding(
            padding: EdgeInsets.only(right: gaps[i]),
            child: GestureDetector(
              onTap: () => setState(() {
                _selectedFilter = i;
                _page = 1; // kembali ke halaman pertama saat filter diganti
              }),
              child: Container(
                width: _filterWidths[i],
                height: 21,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? chipActiveBg : chipInactiveBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: active ? chipActiveBorder : chipInactiveBorder,
                    width: 1,
                  ),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 3,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  _filters[i],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : chipInactiveText,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ================= ITEM =================
  Widget _buildItem(NotifItem item) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _bukaDetail(item), // kartu & tanda panah -> detail pengaduan
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: cardBorder, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: iconCircle,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.check_box_outlined,
                size: 21,
                color: glyphNavy,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.judul,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: navy,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      item.pesan,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1A1A1A),
                        height: 1.1,
                      ),
                    ),
                    Text(
                      item.waktu,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1A1A1A),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, size: 22, color: Color(0xFF555555)),
          ],
        ),
      ),
    );
  }

  // ================= PAGINATION =================
  Widget _buildPagination(int totalPages) {
    if (totalPages <= 1) return const SizedBox.shrink();

    // tampilkan maksimal 5 nomor halaman
    final first = (_page - 2).clamp(1, math.max(1, totalPages - 4)).toInt();
    final last = math.min(totalPages, first + 4);

    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _arrowButton(
            Icons.chevron_left,
            enabled: _page > 1,
            onTap: () => setState(() => _page--),
          ),
          for (int p = first; p <= last; p++) _pageButton(p),
          _arrowButton(
            Icons.chevron_right,
            enabled: _page < totalPages,
            onTap: () => setState(() => _page++),
          ),
        ],
      ),
    );
  }

  Widget _pageButton(int p) {
    final active = p == _page;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _page = p),
      child: Container(
        constraints: const BoxConstraints(minWidth: 26),
        height: 26,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? chipActiveBg : cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? chipActiveBorder : cardBorder,
            width: 1,
          ),
        ),
        child: Text(
          '$p',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : chipActiveBg,
          ),
        ),
      ),
    );
  }

  Widget _arrowButton(
    IconData icon, {
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Container(
        width: 26,
        height: 26,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 22,
          color: enabled ? const Color(0xFF555555) : const Color(0xFFCCD6D6),
        ),
      ),
    );
  }

  // ================= BOTTOM NAV =================
  Widget _buildBottomNav() {
    return Container(
      height: 84,
      decoration: BoxDecoration(
        color: const Color(0xFFFCFAF7),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 6,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home_filled, 38, navInactive, () {
            Navigator.maybePop(context); // kembali ke dashboard
          }),
          _navItem(Icons.assignment_turned_in, 32, navInactive, () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                settings: const RouteSettings(name: '/petugas/daftar-tugas'),
                builder: (_) => const DaftarGuru(),
              ),
            );
          }),
          _navItem(Icons.notifications, 32, blueIcon, () {}),
          _navItem(Icons.account_circle, 32, navInactive, () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ProfilGuru()),
            );
          }),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, double size, Color color, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 60,
        height: 60,
        child: Icon(icon, size: size, color: color),
      ),
    );
  }
}