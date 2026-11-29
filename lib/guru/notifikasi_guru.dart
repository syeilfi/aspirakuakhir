
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
  final Pengaduan pengaduan;

  const NotifItem({
    required this.judul,
    required this.pesan,
    required this.waktu,
    required this.jenis,
    required this.pengaduan,
  });
}

/// Penyimpanan notifikasi dari database.
/// Hanya berisi tugas baru yang status penugasannya Ditugaskan.
class NotifikasiGuru {
  static final ValueNotifier<List<NotifItem>> items =
      ValueNotifier<List<NotifItem>>([]);

  static void tambahStatusSelesai(Pengaduan p) {}
}

// ======================================================================
// HALAMAN NOTIFIKASI
// ======================================================================

class PetugasNotifikasiPage extends StatefulWidget {
  const PetugasNotifikasiPage({super.key});

  @override
  State<PetugasNotifikasiPage> createState() =>
      _PetugasNotifikasiPageState();
}

class _PetugasNotifikasiPageState
    extends State<PetugasNotifikasiPage> {
  static const Color navy = Color(0xFF243A9B);
  static const Color glyphNavy = Color(0xFF1F3A8F);
  static const Color blueIcon = Color(0xFF2F63A0);
  static const Color navInactive = Color(0xFF5FA3C7);

  static const Color chipActiveBg = Color(0xFF5B86B5);
  static const Color chipActiveBorder = Color(0xFF3368A0);

  static const Color cardBg = Color(0xFFF3F8F8);
  static const Color cardBorder = Color(0xFFBCCFCF);
  static const Color iconCircle = Color(0xFFB0CFDF);

  static const int _perPage = 6;

  int _page = 1;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    NotifikasiGuru.items.addListener(_onDataBerubah);
    _muatNotifikasi();
  }

  @override
  void dispose() {
    NotifikasiGuru.items.removeListener(_onDataBerubah);
    super.dispose();
  }

  void _onDataBerubah() {
    if (mounted) setState(() {});
  }

  // =======================================================
  // FORMAT TANGGAL
  // =======================================================

  String _formatTanggal(DateTime tanggal) {
    const bulan = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'Mei', 'Jun', 'Jul', 'Agu',
      'Sep', 'Okt', 'Nov', 'Des',
    ];

    return '${tanggal.day.toString().padLeft(2, '0')} '
        '${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  String _formatWaktu(DateTime tanggal) {
    final jam = tanggal.hour.toString().padLeft(2, '0');
    final menit = tanggal.minute.toString().padLeft(2, '0');

    return '${_formatTanggal(tanggal)}, $jam:$menit';
  }

  int? _ambilId(dynamic nilai) {
    if (nilai == null) return null;
    return int.tryParse(nilai.toString());
  }

  // =======================================================
  // MENGAMBIL NOTIFIKASI DARI SUPABASE
  // =======================================================

  Future<void> _muatNotifikasi() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      debugPrint('========== DEBUG NOTIFIKASI PETUGAS ==========');
      debugPrint('USER LOGIN: ${user?.id}');
      debugPrint('EMAIL LOGIN: ${user?.email}');

      if (user == null) {
        throw Exception(
          'Sesi login tidak ditemukan. Silakan login kembali.',
        );
      }

      // 1. Cari akun petugas yang sedang login.
      final akun = await supabase
          .from('akun')
          .select('id_akun, username, email, role')
          .eq('auth_user_id', user.id)
          .maybeSingle();

      debugPrint('DATA AKUN LOGIN: $akun');

      if (akun == null) {
        throw Exception('Data akun petugas tidak ditemukan.');
      }

      final idAkun = akun['id_akun'];

      debugPrint('ID AKUN LOGIN: $idAkun');
      debugPrint('USERNAME LOGIN: ${akun['username']}');

      // 2. Cari ID petugas.
      final petugas = await supabase
          .from('petugas')
          .select('id_petugas, nama_petugas, id_akun')
          .eq('id_akun', idAkun)
          .maybeSingle();

      debugPrint('DATA PETUGAS LOGIN: $petugas');

      if (petugas == null) {
        throw Exception('Data petugas tidak ditemukan.');
      }

      final idPetugas = petugas['id_petugas'];

      debugPrint('ID PETUGAS LOGIN: $idPetugas');
      debugPrint('NAMA PETUGAS: ${petugas['nama_petugas']}');

      // 3. Ambil semua penugasan milik petugas terlebih dahulu.
      // Pemeriksaan ini membantu mengetahui apakah data terbaca
      // sebelum difilter berdasarkan status Ditugaskan.
      final semuaPenugasan = await supabase
          .from('penugasan')
          .select('''
            id_penugasan,
            id_pengaduan,
            id_petugas,
            tanggal_penugasan,
            status_penugasan
          ''')
          .eq('id_petugas', idPetugas)
          .order('tanggal_penugasan', ascending: false);

      debugPrint('SEMUA PENUGASAN PETUGAS: $semuaPenugasan');
      debugPrint(
        'JUMLAH SEMUA PENUGASAN: ${semuaPenugasan.length}',
      );

      // 4. Ambil hanya tugas baru berstatus Ditugaskan.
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
          .ilike('status_penugasan', 'Ditugaskan')
          .order('tanggal_penugasan', ascending: false);

      debugPrint('HASIL QUERY NOTIFIKASI: $hasil');
      debugPrint('JUMLAH TUGAS BARU: ${hasil.length}');

      final List<NotifItem> daftar = [];

      for (final item in hasil) {
        debugPrint('------------------------------------------');
        debugPrint('DATA ITEM PENUGASAN: $item');

        dynamic laporan = item['pengaduan'];

        if (laporan is List) {
          if (laporan.isEmpty) {
            debugPrint('RELATION PENGADUAN KOSONG');
            continue;
          }
          laporan = laporan.first;
        }

        if (laporan is! Map) {
          debugPrint('RELATION PENGADUAN TIDAK VALID: $laporan');
          continue;
        }

        debugPrint('DATA PENGADUAN: $laporan');

        final judul = (laporan['judul'] ?? 'Pengaduan').toString();

        String namaBarang = judul;
        String kondisi = '';

        if (judul.toLowerCase().endsWith(' rusak')) {
          namaBarang = judul.substring(0, judul.length - 6).trim();
          kondisi = 'Rusak';
        }

        final kategoriData = laporan['kategori'];
        String kategori = 'Umum';

        if (kategoriData is Map) {
          kategori =
              (kategoriData['nama_kategori'] ?? 'Umum').toString();
        } else if (kategoriData is List &&
            kategoriData.isNotEmpty) {
          kategori =
              (kategoriData.first['nama_kategori'] ?? 'Umum')
                  .toString();
        }

        String pengirim = 'Siswa';
        final idSiswa = laporan['id_siswa'];

        if (idSiswa != null) {
          try {
            final dataSiswa = await supabase
                .from('siswa')
                .select('nama_siswa')
                .eq('id_siswa', idSiswa)
                .maybeSingle();

            debugPrint('DATA SISWA: $dataSiswa');

            if (dataSiswa != null) {
              pengirim =
                  (dataSiswa['nama_siswa'] ?? 'Siswa').toString();
            }
          } catch (e) {
            debugPrint('GAGAL MENGAMBIL NAMA SISWA: $e');
          }
        }

        final judulLower = judul.toLowerCase();

        JenisBarang jenis = JenisBarang.kipas;

        if (judulLower.contains('meja')) {
          jenis = JenisBarang.meja;
        } else if (judulLower.contains('kursi')) {
          jenis = JenisBarang.kursi;
        } else if (judulLower.contains('kipas')) {
          jenis = JenisBarang.kipas;
        }

        String tanggalPengaduan = '-';
        final tanggalMentah = laporan['tanggal_pengaduan'];

        if (tanggalMentah != null) {
          final parsed =
              DateTime.tryParse(tanggalMentah.toString());

          if (parsed != null) {
            tanggalPengaduan = _formatTanggal(parsed);
          }
        }

        DateTime waktuNotifikasi = DateTime.now();
        final tanggalPenugasan = item['tanggal_penugasan'];

        if (tanggalPenugasan != null) {
          final parsed =
              DateTime.tryParse(tanggalPenugasan.toString());

          if (parsed != null) {
            waktuNotifikasi = parsed.toLocal();
          }
        }

        final idPengaduan = _ambilId(
          laporan['id_pengaduan'] ?? item['id_pengaduan'],
        );

        final idPenugasan = _ambilId(item['id_penugasan']);

        final pengaduan = Pengaduan(
          idPengaduan: idPengaduan,
          idPenugasan: idPenugasan,
          namaBarang: namaBarang,
          kondisi: kondisi,
          kategori: kategori,
          tanggal: tanggalPengaduan,
          jenis: jenis,
          status: StatusPengaduan.ditugaskan,
          deskripsi: (laporan['deskripsi'] ?? '-').toString(),
          pengirim: pengirim,
          lokasi: (laporan['lokasi'] ?? '-').toString(),
          fotoBukti: (laporan['foto_bukti'] ?? '').toString(),
        );

        daftar.add(
          NotifItem(
            judul: 'Tugas Baru',
            pesan: 'Anda ditugaskan untuk menangani pengaduan\n$pengirim',
            waktu: _formatWaktu(waktuNotifikasi),
            jenis: JenisNotif.tugasBaru,
            pengaduan: pengaduan,
          ),
        );
      }

      if (!mounted) return;

      NotifikasiGuru.items.value = daftar;

      setState(() {
        _loading = false;
        _page = 1;
      });

      debugPrint('JUMLAH NOTIFIKASI YANG DITAMPILKAN: ${daftar.length}');
      debugPrint('========== SELESAI DEBUG NOTIFIKASI ==========');
    } catch (e, stackTrace) {
      debugPrint('GAGAL MEMUAT NOTIFIKASI: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  // =======================================================
  // FILTER NOTIFIKASI
  // =======================================================

  List<NotifItem> get _filtered {
    return NotifikasiGuru.items.value
        .where((e) => e.jenis == JenisNotif.tugasBaru)
        .toList();
  }

  // =======================================================
  // BUKA DETAIL PENGADUAN
  // =======================================================

  Future<void> _bukaDetail(NotifItem item) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailLaporan(data: item.pengaduan),
      ),
    );

    if (mounted) {
      _muatNotifikasi();
    }
  }

  // =======================================================
  // BUILD
  // =======================================================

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
                                  'Gagal memuat notifikasi:\n$_error',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: _muatNotifikasi,
                                  child: const Text('Coba Lagi'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : pageItems.isEmpty
                          ? const Center(
                              child: Text(
                                'Belum ada notifikasi',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 33),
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

  // ================= ITEM =================

  Widget _buildItem(NotifItem item) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _bukaDetail(item),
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
          _navItem(Icons.assignment_turned_in, 32, navInactive, () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                settings: const RouteSettings(
                  name: '/petugas/daftar-tugas',
                ),
                builder: (_) => const DaftarTugas(),
              ),
            );
          }),
          _navItem(Icons.notifications, 32, blueIcon, () {}),
          _navItem(Icons.account_circle, 32, navInactive, () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfilGuru(),
              ),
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
