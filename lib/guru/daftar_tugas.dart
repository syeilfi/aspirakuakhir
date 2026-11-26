import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'detail_laporan.dart';
import 'notifikasi_guru.dart';
import 'profil_guru.dart';

/// Halaman Daftar Tugas Pengaduan (Petugas)
/// [filterAwal]: 0 = Ditugaskan, 1 = Proses, 2 = Selesai
class DaftarTugas extends StatefulWidget {
  final int filterAwal;

  const DaftarTugas({super.key, this.filterAwal = 0});

  @override
  State<DaftarTugas> createState() => _PetugasDaftarTugasPageState();
}

class _PetugasDaftarTugasPageState extends State<DaftarTugas> {
  // ====== WARNA ======
  static const Color navy = Color(0xFF243A9B);
  static const Color glyphNavy = Color(0xFF1F3A8F);
  static const Color blueIcon = Color(0xFF2F63A0);
  static const Color navInactive = Color(0xFF5FA3C7);

  static const Color chipActiveBg = Color(0xFF5B86B5);
  static const Color chipActiveBorder = Color(0xFF3368A0);
  static const Color chipInactiveBg = Color(0xFFF0F6F8);
  static const Color chipInactiveBorder = Color(0xFFD8E5EB);
  static const Color chipInactiveText = Color(0xFFB9D1DC);

  static const Color cardBg = Color(0xFFF4F9F9);
  static const Color cardBorder = Color(0xFFB7CBCB);
  static const Color iconCircle = Color(0xFFB0CFDF);
  static const Color badgeBg = Color(0xFFA9CCE0);
  static const Color badgeBorder = Color(0xFF4F7DAF);
  static const Color badgeText = Color(0xFF2F5F9E);

  late int _selectedFilter;
  static const _filters = ['Ditugaskan', 'Proses', 'Selesai'];
  static const _filterStatus = [
    StatusPengaduan.ditugaskan,
    StatusPengaduan.proses,
    StatusPengaduan.selesai,
  ];
  static const _filterWidths = [82.0, 90.0, 88.0];

  // Pagination
  static const int _perPage = 6;
  int _page = 1;

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.filterAwal;
  }

  // Data contoh (ganti dengan data dari database/API)
  static final List<Pengaduan> _items = _buatData();

  static List<Pengaduan> _buatData() {
    const barang = ['Meja', 'Kursi', 'Kipas'];
    const jenis = [JenisBarang.meja, JenisBarang.kursi, JenisBarang.kipas];
    const deskripsi = [
      'Meja rusak, bagian kaki goyang\ndan tidak stabil saat dipakai\nbelajar',
      'Kursi rusak, sandaran patah\nsehingga tidak nyaman untuk\ndiduduki',
      'Kipas rusak mulai 2 hari yang lalu.\nMohon segera diperbarui karena\nsangat panas saat pembelajaran',
    ];
    // Jurusan: Tkj, Rpl, Metro, Elin
    const kelas = [
      'XII-Rpl B', 'X-Tkj A', 'XII-Metro A', 'XI-Elin A',
      'XI-Tkj C', 'X-Rpl A', 'X-Metro B', 'XII-Elin B',
    ];
    const tanggal = [
      '12 Sep 2026', '25 Sep 2026', '07 Okt 2026', '12 Okt 2026',
    ];
    const pengirim = [
      'Adinda Azahra', 'Galang Atmaja', 'Rizky Pratama', 'Nabila Putri',
    ];
    const statusList = [
      StatusPengaduan.ditugaskan,
      StatusPengaduan.proses,
      StatusPengaduan.selesai,
    ];
    // jumlah data tiap status: Ditugaskan, Proses, Selesai
    const jumlah = [8, 7, 13];

    final hasil = <Pengaduan>[];
    for (int s = 0; s < statusList.length; s++) {
      for (int i = 0; i < jumlah[s]; i++) {
        final b = (i + s) % 3;
        hasil.add(
          Pengaduan(
            namaBarang:
                '${barang[b]} Kelas ${kelas[(i * 3 + s) % kelas.length]}',
            kondisi: 'Rusak',
            kategori: 'Fasilitas',
            tanggal: tanggal[(i + s) % tanggal.length],
            jenis: jenis[b],
            status: statusList[s],
            deskripsi: deskripsi[b],
            pengirim: pengirim[(i + s) % pengirim.length],
          ),
        );
      }
    }
    return hasil;
  }

  List<Pengaduan> get _filtered =>
      _items.where((e) => e.status == _filterStatus[_selectedFilter]).toList();

  void _openDetail(Pengaduan item) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailLaporan(data: item)),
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
              padding: EdgeInsets.only(left: 31),
              child: Text(
                'Daftar Tugas Pengaduan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: navy,
                ),
              ),
            ),
            const SizedBox(height: 26),
            _buildFilters(),
            const SizedBox(height: 35),
            Expanded(
              child: pageItems.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada tugas',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 31),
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
    return Padding(
      padding: const EdgeInsets.only(left: 31),
      child: Row(
        children: List.generate(_filters.length, (i) {
          final active = i == _selectedFilter;
          return Padding(
            padding: const EdgeInsets.only(right: 15),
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
  Widget _buildItem(Pengaduan item) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openDetail(item), // seluruh kartu (termasuk badge) bisa ditekan
      child: Container(
        height: 59,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: cardBorder, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: iconCircle,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: JenisBarangIcon(
                jenis: item.jenis,
                size: 22,
                color: glyphNavy,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${item.namaBarang}\n${item.kondisi}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: navy,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      item.kategori,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1A1A1A),
                        height: 1.15,
                      ),
                    ),
                    Text(
                      item.tanggal,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1A1A1A),
                        height: 1.15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 68,
              height: 19,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: badgeBorder, width: 1),
              ),
              child: Text(
                item.status.label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: badgeText,
                ),
              ),
            ),
            const SizedBox(width: 4),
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
          _navItem(Icons.assignment_turned_in, 32, blueIcon, () {}),
          _navItem(Icons.notifications, 32, navInactive, () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                settings: const RouteSettings(name: '/petugas/notifikasi'),
                builder: (_) => const PetugasNotifikasiPage(),
              ),
            );
          }),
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

// ======================================================================
// DATA PENGADUAN & IKON (dipakai juga oleh detaillaporan.dart)
// ======================================================================

// ======================= DATA =======================

enum JenisBarang { meja, kursi, kipas }

enum StatusPengaduan { menunggu, ditugaskan, proses, selesai }

extension StatusPengaduanLabel on StatusPengaduan {
  String get label {
    switch (this) {
      case StatusPengaduan.menunggu:
        return 'Menunggu';
      case StatusPengaduan.ditugaskan:
        return 'Ditugaskan';
      case StatusPengaduan.proses:
        return 'Proses';
      case StatusPengaduan.selesai:
        return 'Selesai';
    }
  }
}

class Pengaduan {
  final String namaBarang; // contoh: 'Kipas Kelas XII-Metro B'
  final String kondisi; // contoh: 'Rusak'
  final String kategori;
  final String tanggal;
  final JenisBarang jenis;
  final StatusPengaduan status;
  final String deskripsi;
  final String pengirim;
  final String fotoAsset;

  const Pengaduan({
    required this.namaBarang,
    required this.kondisi,
    required this.kategori,
    required this.tanggal,
    required this.jenis,
    required this.status,
    required this.deskripsi,
    required this.pengirim,
    this.fotoAsset = 'assets/images/foto_bukti.jpg',
  });

  String get judul => '$namaBarang $kondisi';

  Pengaduan copyWith({StatusPengaduan? status}) => Pengaduan(
        namaBarang: namaBarang,
        kondisi: kondisi,
        kategori: kategori,
        tanggal: tanggal,
        jenis: jenis,
        status: status ?? this.status,
        deskripsi: deskripsi,
        pengirim: pengirim,
        fotoAsset: fotoAsset,
      );

  /// Data persis seperti yang ada di desain halaman detail.
  static const Pengaduan contohDesain = Pengaduan(
    namaBarang: 'Kipas Kelas XII-Metro B',
    kondisi: 'Rusak',
    kategori: 'Fasilitas',
    tanggal: '25 Sep 2026',
    jenis: JenisBarang.kipas,
    status: StatusPengaduan.menunggu,
    deskripsi: 'Kipas dikelas XII Elin A rusak\n'
        'mulai 2 hari yang lalu. Mohon segera\n'
        'diperbarui karena sangat panas\n'
        'saat pembelajaran',
    pengirim: 'Adinda Azahra',
  );
}

// ======================= IKON =======================
/// Ikon meja / kursi / kipas (digambar manual dengan CustomPainter).
class JenisBarangIcon extends StatelessWidget {
  final JenisBarang jenis;
  final double size;
  final Color color;

  const JenisBarangIcon({
    super.key,
    required this.jenis,
    required this.size,
    this.color = const Color(0xFF1F3A8F),
  });

  @override
  Widget build(BuildContext context) {
    final CustomPainter painter;
    switch (jenis) {
      case JenisBarang.meja:
        painter = MejaIconPainter(color);
        break;
      case JenisBarang.kursi:
        painter = KursiIconPainter(color);
        break;
      case JenisBarang.kipas:
        painter = KipasIconPainter(color);
        break;
    }
    return SizedBox(width: size, height: size, child: CustomPaint(painter: painter));
  }
}

class MejaIconPainter extends CustomPainter {
  final Color color;
  const MejaIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 20;
    final fill = Paint()..color = color;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * u
      ..strokeCap = StrokeCap.round;

    // papan meja
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(1 * u, 3 * u, 18 * u, 4.5 * u), Radius.circular(1.2 * u)),
      fill,
    );
    // rangka bawah
    canvas.drawRect(Rect.fromLTWH(3.5 * u, 8.5 * u, 13 * u, 2.5 * u), fill);
    // kaki
    canvas.drawLine(Offset(4.5 * u, 11 * u), Offset(4.5 * u, 18 * u), line);
    canvas.drawLine(Offset(15.5 * u, 11 * u), Offset(15.5 * u, 18 * u), line);
  }

  @override
  bool shouldRepaint(covariant MejaIconPainter old) => old.color != color;
}

class KursiIconPainter extends CustomPainter {
  final Color color;
  const KursiIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 20;
    final fill = Paint()..color = color;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8 * u
      ..strokeCap = StrokeCap.round;

    // sandaran
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(4 * u, 1.5 * u, 12 * u, 7 * u), Radius.circular(1.5 * u)),
      fill,
    );
    // dudukan
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(2 * u, 10 * u, 16 * u, 3.5 * u), Radius.circular(1.2 * u)),
      fill,
    );
    // kaki
    canvas.drawLine(Offset(5 * u, 13.5 * u), Offset(5 * u, 18.5 * u), line);
    canvas.drawLine(Offset(15 * u, 13.5 * u), Offset(15 * u, 18.5 * u), line);
  }

  @override
  bool shouldRepaint(covariant KursiIconPainter old) => old.color != color;
}

class KipasIconPainter extends CustomPainter {
  final Color color;
  const KipasIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 20;
    final c = Offset(size.width / 2, size.height / 2);
    final fill = Paint()..color = color;
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6 * u;

    // cincin luar
    canvas.drawCircle(c, 9 * u, ring);

    // 4 baling-baling
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(math.pi / 4);
    for (int i = 0; i < 4; i++) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(0, -4.2 * u), width: 4.6 * u, height: 6.6 * u),
        fill,
      );
      canvas.rotate(math.pi / 2);
    }
    canvas.restore();

    // poros tengah
    canvas.drawCircle(c, 1.6 * u, fill);
  }

  @override
  bool shouldRepaint(covariant KipasIconPainter old) => old.color != color;
}