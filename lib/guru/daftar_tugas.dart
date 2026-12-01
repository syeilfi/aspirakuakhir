
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'detail_laporan.dart';
import 'notifikasi_guru.dart';
import 'profil_guru.dart';

/// Halaman Daftar Tugas Pengaduan (Petugas)
/// filterAwal: 0 = Menunggu, 1 = Proses, 2 = Selesai
class DaftarTugas extends StatefulWidget {
  final int filterAwal;

  const DaftarTugas({super.key, this.filterAwal = 0});

  @override
  State<DaftarTugas> createState() => _PetugasDaftarTugasPageState();
}

class _PetugasDaftarTugasPageState extends State<DaftarTugas> {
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

  static const _filters = ['Menunggu', 'Proses', 'Selesai'];

  static const _filterStatus = [
    StatusPengaduan.menunggu,
    StatusPengaduan.proses,
    StatusPengaduan.selesai,
  ];

  static const _filterWidths = [82.0, 90.0, 88.0];

  static const int _perPage = 6;
  int _page = 1;

  List<Pengaduan> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.filterAwal.clamp(0, 2);
    _muatTugas();
  }

  // =======================================================
  // MENGAMBIL TUGAS DARI SUPABASE
  // =======================================================

  Future<void> _muatTugas() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception(
          'Sesi login tidak ditemukan. Silakan login kembali.',
        );
      }

      // 1. Cari akun yang sedang login.
      final akun = await supabase
          .from('akun')
          .select('id_akun')
          .eq('auth_user_id', user.id)
          .maybeSingle();

      debugPrint('AKUN LOGIN: $akun');

      if (akun == null) {
        throw Exception('Data akun Guru tidak ditemukan.');
      }

      // 2. Cari data petugas berdasarkan akun.
      final petugas = await supabase
          .from('petugas')
          .select('id_petugas')
          .eq('id_akun', akun['id_akun'])
          .maybeSingle();

      debugPrint('DATA PETUGAS LOGIN: $petugas');

      if (petugas == null) {
        throw Exception('Data petugas tidak ditemukan.');
      }

      final idPetugas = petugas['id_petugas'];

      // 3. Ambil penugasan milik petugas yang login.
      final hasil = await supabase
          .from('penugasan')
          .select('''
            id_penugasan,
            id_pengaduan,
            id_petugas,
            tanggal_penugasan,
            status_penugasan,
            pengaduan (
              id_pengaduan,
              id_siswa,
              is_anonim,
              identitas_guru_terbuka,
              judul,
              tanggal_pengaduan,
              status_saat_ini,
              lokasi,
              deskripsi,
              foto_bukti,
              kategori (nama_kategori)
            )
          ''')
          .eq('id_petugas', idPetugas)
          .order('tanggal_penugasan', ascending: false);

      debugPrint('HASIL PENUGASAN: $hasil');

      final List<Pengaduan> daftar = [];

      for (final item in hasil) {
        final laporan = item['pengaduan'];

        if (laporan == null) continue;

        final judul = (laporan['judul'] ?? 'Pengaduan').toString();

        // Memisahkan nama barang dan kondisi.
        String namaBarang = judul;
        String kondisi = '';

        if (judul.toLowerCase().endsWith(' rusak')) {
          namaBarang = judul.substring(0, judul.length - 6).trim();
          kondisi = 'Rusak';
        }

        // Mengambil kategori.
        final kategoriData = laporan['kategori'];
        String kategori = 'Umum';

        if (kategoriData is Map) {
          kategori =
              (kategoriData['nama_kategori'] ?? 'Umum').toString();
        } else if (kategoriData is List && kategoriData.isNotEmpty) {
          kategori =
              (kategoriData.first['nama_kategori'] ?? 'Umum').toString();
        }

        // =================================================
        // 4. CEK IDENTITAS ANONIM GURU
        // =================================================

        final bool isAnonim = laporan['is_anonim'] == true;

        final bool identitasGuruTerbuka =
            laporan['identitas_guru_terbuka'] == true;

        String pengirim = 'Siswa';

        final idSiswa = laporan['id_siswa'];

        // Nama siswa diambil jika:
        // 1. Pengaduan bukan anonim.
        // 2. Pengaduan anonim tetapi identitas sudah dibuka Guru.
        if (!isAnonim || identitasGuruTerbuka) {
          if (idSiswa != null) {
            try {
              final dataSiswa = await supabase
                  .from('siswa')
                  .select('nama_siswa')
                  .eq('id_siswa', idSiswa)
                  .maybeSingle();

              if (dataSiswa != null) {
                pengirim =
                    (dataSiswa['nama_siswa'] ?? 'Siswa').toString();
              }
            } catch (e) {
              debugPrint('GAGAL MENGAMBIL NAMA SISWA: $e');
            }
          }
        } else {
          pengirim = 'Anonim';
        }

        debugPrint('STATUS ANONIM: $isAnonim');
        debugPrint(
          'IDENTITAS GURU TERBUKA: $identitasGuruTerbuka',
        );
        debugPrint('PENGIRIM: $pengirim');

        // Menentukan ikon berdasarkan judul laporan.
        final judulLower = judul.toLowerCase();

        JenisBarang jenis = JenisBarang.kipas;

        if (judulLower.contains('meja')) {
          jenis = JenisBarang.meja;
        } else if (judulLower.contains('kursi')) {
          jenis = JenisBarang.kursi;
        } else if (judulLower.contains('kipas')) {
          jenis = JenisBarang.kipas;
        }

        // Menentukan status berdasarkan status penugasan.
        final statusPenugasan =
            (item['status_penugasan'] ?? '')
                .toString()
                .trim()
                .toLowerCase();

        StatusPengaduan status;

        if (statusPenugasan == 'ditugaskan') {
          continue;
        } else if (statusPenugasan == 'menunggu') {
          status = StatusPengaduan.menunggu;
        } else if (statusPenugasan == 'proses') {
          status = StatusPengaduan.proses;
        } else if (statusPenugasan == 'selesai') {
          status = StatusPengaduan.selesai;
        } else {
          continue;
        }

        // Format tanggal.
        final tanggalMentah = laporan['tanggal_pengaduan'];
        String tanggal = '-';

        if (tanggalMentah != null) {
          final parsed = DateTime.tryParse(tanggalMentah.toString());

          if (parsed != null) {
            const bulan = [
              'Jan', 'Feb', 'Mar', 'Apr',
              'Mei', 'Jun', 'Jul', 'Agu',
              'Sep', 'Okt', 'Nov', 'Des',
            ];

            tanggal =
                '${parsed.day.toString().padLeft(2, '0')} '
                '${bulan[parsed.month - 1]} ${parsed.year}';
          }
        }

        // Mengambil ID dari database.
        final idPengaduan = int.tryParse(
          (laporan['id_pengaduan'] ?? item['id_pengaduan']).toString(),
        );

        final idPenugasan = int.tryParse(
          item['id_penugasan'].toString(),
        );

        // Menambahkan data pengaduan ke daftar.
        daftar.add(
          Pengaduan(
            idPengaduan: idPengaduan,
            idPenugasan: idPenugasan,
            namaBarang: namaBarang,
            kondisi: kondisi,
            kategori: kategori,
            tanggal: tanggal,
            jenis: jenis,
            status: status,
            deskripsi: (laporan['deskripsi'] ?? '-').toString(),
            pengirim: pengirim,
            lokasi: (laporan['lokasi'] ?? '-').toString(),
            fotoBukti: (laporan['foto_bukti'] ?? '').toString(),
            isAnonim: isAnonim,
          ),
        );
      }

      if (!mounted) return;

      setState(() {
        _items = daftar;
        _loading = false;
        _page = 1;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  List<Pengaduan> get _filtered {
    return _items
        .where((e) => e.status == _filterStatus[_selectedFilter])
        .toList();
  }

  void _openDetail(Pengaduan item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailLaporan(data: item),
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
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: navy),
                    )
                  : _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(25),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 35,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Gagal memuat daftar tugas:\n$_error',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: _muatTugas,
                                  child: const Text('Coba Lagi'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : pageItems.isEmpty
                          ? const Center(
                              child: Text(
                                'Belum ada tugas',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 31),
                              itemCount: pageItems.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 6),
                              itemBuilder: (_, i) =>
                                  _buildItem(pageItems[i]),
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
                _page = 1;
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
      onTap: () => _openDetail(item),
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
            const Icon(
              Icons.chevron_right,
              size: 22,
              color: Color(0xFF555555),
            ),
          ],
        ),
      ),
    );
  }

  // ================= PAGINATION =================

  Widget _buildPagination(int totalPages) {
    if (totalPages <= 1) return const SizedBox.shrink();

    final first =
        (_page - 2).clamp(1, math.max(1, totalPages - 4)).toInt();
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
          color: enabled
              ? const Color(0xFF555555)
              : const Color(0xFFCCD6D6),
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
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(14)),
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
            Navigator.maybePop(context);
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

  Widget _navItem(
    IconData icon,
    double size,
    Color color,
    VoidCallback onTap,
  ) {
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

// =======================================================
// MODEL DATA PENGADUAN
// =======================================================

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
  final int? idPengaduan;
  final int? idPenugasan;

  final String namaBarang;
  final String kondisi;
  final String kategori;
  final String tanggal;
  final JenisBarang jenis;
  final StatusPengaduan status;
  final String deskripsi;
  final String pengirim;

  final String lokasi;
  final String fotoBukti;
  final String fotoAsset;

  // Status anonim pengaduan.
  final bool isAnonim;

  const Pengaduan({
    this.idPengaduan,
    this.idPenugasan,
    required this.namaBarang,
    required this.kondisi,
    required this.kategori,
    required this.tanggal,
    required this.jenis,
    required this.status,
    required this.deskripsi,
    required this.pengirim,
    this.lokasi = '-',
    this.fotoBukti = '',
    this.fotoAsset = 'assets/images/foto_bukti.jpg',
    this.isAnonim = false,
  });

  String get judul => '$namaBarang $kondisi'.trim();

  Pengaduan copyWith({
    int? idPengaduan,
    int? idPenugasan,
    String? namaBarang,
    String? kondisi,
    String? kategori,
    String? tanggal,
    JenisBarang? jenis,
    StatusPengaduan? status,
    String? deskripsi,
    String? pengirim,
    String? lokasi,
    String? fotoBukti,
    String? fotoAsset,
    bool? isAnonim,
  }) {
    return Pengaduan(
      idPengaduan: idPengaduan ?? this.idPengaduan,
      idPenugasan: idPenugasan ?? this.idPenugasan,
      namaBarang: namaBarang ?? this.namaBarang,
      kondisi: kondisi ?? this.kondisi,
      kategori: kategori ?? this.kategori,
      tanggal: tanggal ?? this.tanggal,
      jenis: jenis ?? this.jenis,
      status: status ?? this.status,
      deskripsi: deskripsi ?? this.deskripsi,
      pengirim: pengirim ?? this.pengirim,
      lokasi: lokasi ?? this.lokasi,
      fotoBukti: fotoBukti ?? this.fotoBukti,
      fotoAsset: fotoAsset ?? this.fotoAsset,
      isAnonim: isAnonim ?? this.isAnonim,
    );
  }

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

// =======================================================
// IKON MEJA / KURSI / KIPAS
// =======================================================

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

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: painter),
    );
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

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(1 * u, 3 * u, 18 * u, 4.5 * u),
        Radius.circular(1.2 * u),
      ),
      fill,
    );

    canvas.drawRect(
      Rect.fromLTWH(3.5 * u, 8.5 * u, 13 * u, 2.5 * u),
      fill,
    );

    canvas.drawLine(
      Offset(4.5 * u, 11 * u),
      Offset(4.5 * u, 18 * u),
      line,
    );

    canvas.drawLine(
      Offset(15.5 * u, 11 * u),
      Offset(15.5 * u, 18 * u),
      line,
    );
  }

  @override
  bool shouldRepaint(covariant MejaIconPainter old) =>
      old.color != color;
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

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4 * u, 1.5 * u, 12 * u, 7 * u),
        Radius.circular(1.5 * u),
      ),
      fill,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(2 * u, 10 * u, 16 * u, 3.5 * u),
        Radius.circular(1.2 * u),
      ),
      fill,
    );

    canvas.drawLine(
      Offset(5 * u, 13.5 * u),
      Offset(5 * u, 18.5 * u),
      line,
    );

    canvas.drawLine(
      Offset(15 * u, 13.5 * u),
      Offset(15 * u, 18.5 * u),
      line,
    );
  }

  @override
  bool shouldRepaint(covariant KursiIconPainter old) =>
      old.color != color;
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

    canvas.drawCircle(c, 9 * u, ring);

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(math.pi / 4);

    for (int i = 0; i < 4; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(0, -4.2 * u),
          width: 4.6 * u,
          height: 6.6 * u,
        ),
        fill,
      );
      canvas.rotate(math.pi / 2);
    }

    canvas.restore();
    canvas.drawCircle(c, 1.6 * u, fill);
  }

  @override
  bool shouldRepaint(covariant KipasIconPainter old) =>
      old.color != color;
}
