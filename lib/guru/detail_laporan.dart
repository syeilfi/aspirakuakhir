
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'daftar_tugas.dart';
import 'ubah_status.dart';

class DetailLaporan extends StatefulWidget {
  final Pengaduan? data;

  const DetailLaporan({super.key, this.data});

  @override
  State<DetailLaporan> createState() => _DetailLaporanState();
}

class _DetailLaporanState extends State<DetailLaporan> {
  static const Color navy = Color(0xFF243A9B);
  static const Color blue = Color(0xFF3368A0);
  static const Color labelBlue = Color(0xFF2F63A0);
  static const Color textDark = Color(0xFF333333);
  static const Color cardBg = Color(0xFFF3F8F8);
  static const Color cardBorder = Color(0xFFBFD0D0);
  static const Color iconCircle = Color(0xFFB0CFDF);
  static const Color glyphNavy = Color(0xFF1F3A8F);
  static const Color badgeBg = Color(0xFFA9CCE0);
  static const Color badgeBorder = Color(0xFF4F7DAF);
  static const Color badgeText = Color(0xFF2F5F9E);

  static const Color lihatBorder = Color(0xFFD1DCDC);
  static const Color lihatIcon = Color(0xFFB2D3E1);
  static const Color kotakHijau = Color(0xFFC9DEDB);
  static const Color warnaProses = Color(0xFFE9B94E);
  static const Color warnaSelesai = Color(0xFF4DDB5B);

  late final Pengaduan d;
  late Future<String?> _fotoFuture;
  late Future<List<Map<String, dynamic>>> _riwayatFuture;

  // IDENTITAS PENGIRIM
  String _namaPengirim = '';
  bool _identitasTerbuka = false;
  bool _sedangMemuatIdentitas = false;

  @override
  void initState() {
    super.initState();

    d = widget.data ?? Pengaduan.contohDesain;

    _namaPengirim = d.pengirim;

    _identitasTerbuka =
        d.isAnonim &&
        d.pengirim.trim().toLowerCase() != 'anonim';

    _fotoFuture = _ambilFoto();
    _riwayatFuture = _ambilRiwayat();
  }

  // ======================================================
  // LIHAT / SEMBUNYIKAN IDENTITAS PENGIRIM
  // ======================================================

  Future<void> _toggleIdentitas() async {
    if (d.idPengaduan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID pengaduan tidak ditemukan.'),
        ),
      );
      return;
    }

    if (_sedangMemuatIdentitas) return;

    final supabase = Supabase.instance.client;
    final nextValue = !_identitasTerbuka;

    setState(() {
      _sedangMemuatIdentitas = true;
    });

    try {
      String namaBaru = 'Anonim';

      if (nextValue) {
        // Ambil ID siswa dari pengaduan.
        final dataPengaduan = await supabase
            .from('pengaduan')
            .select('id_siswa')
            .eq('id_pengaduan', d.idPengaduan!)
            .maybeSingle();

        if (dataPengaduan == null ||
            dataPengaduan['id_siswa'] == null) {
          throw Exception('Data siswa tidak ditemukan.');
        }

        final idSiswa = dataPengaduan['id_siswa'];

        // Ambil nama siswa.
        final dataSiswa = await supabase
            .from('siswa')
            .select('nama_siswa')
            .eq('id_siswa', idSiswa)
            .maybeSingle();

        if (dataSiswa == null) {
          throw Exception('Nama siswa tidak ditemukan.');
        }

        namaBaru =
            (dataSiswa['nama_siswa'] ?? 'Anonim').toString();

        if (namaBaru.trim().isEmpty) {
          namaBaru = 'Anonim';
        }
      }

      // Update khusus identitas Guru.
      await supabase
          .from('pengaduan')
          .update({
            'identitas_guru_terbuka': nextValue,
          })
          .eq('id_pengaduan', d.idPengaduan!);

      if (!mounted) return;

      setState(() {
        _identitasTerbuka = nextValue;
        _namaPengirim = namaBaru;
        _sedangMemuatIdentitas = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nextValue
                ? 'Identitas pengirim berhasil ditampilkan.'
                : 'Identitas pengirim berhasil disembunyikan.',
          ),
        ),
      );
    } catch (e) {
      debugPrint('Gagal mengubah identitas: $e');

      if (!mounted) return;

      setState(() {
        _sedangMemuatIdentitas = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah identitas: $e'),
        ),
      );
    }
  }

  // ======================================================
  // TAMPILAN IDENTITAS PENGIRIM
  // ======================================================

  Widget _buildIdentitasPengirim() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Dikirim Oleh :'),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _namaPengirim.isEmpty
                    ? 'Anonim'
                    : _namaPengirim,
                style: const TextStyle(
                  fontSize: 12,
                  color: textDark,
                ),
              ),
            ),
          ],
        ),

        if (d.isAnonim) ...[
          const SizedBox(height: 9),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _sedangMemuatIdentitas
                  ? null
                  : _toggleIdentitas,
              icon: _sedangMemuatIdentitas
                  ? const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: navy,
                      ),
                    )
                  : Icon(
                      _identitasTerbuka
                          ? Icons.visibility_off
                          : Icons.visibility,
                      size: 17,
                    ),
              label: Text(
                _sedangMemuatIdentitas
                    ? 'Memuat...'
                    : _identitasTerbuka
                        ? 'Sembunyikan Identitas'
                        : 'Lihat Identitas',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: navy,
                side: const BorderSide(
                  color: lihatBorder,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ======================================================
  // MENGAMBIL FOTO BUKTI DARI STORAGE SUPABASE
  // ======================================================

  Future<String?> _ambilFoto() async {
    final path = d.fotoBukti.trim();

    if (path.isEmpty) return null;

    if (path.startsWith('http://') ||
        path.startsWith('https://')) {
      return path;
    }

    try {
      final url = await Supabase.instance.client.storage
          .from('bukti-pengaduan')
          .createSignedUrl(path, 3600);

      return url;
    } catch (e) {
      debugPrint('Gagal mengambil foto bukti: $e');
      return null;
    }
  }

  // ======================================================
  // MENGAMBIL SEMUA RIWAYAT PENGADUAN
  // ======================================================

  Future<List<Map<String, dynamic>>> _ambilRiwayat() async {
    if (d.idPengaduan == null) return [];

    try {
      final hasil = await Supabase.instance.client
          .from('riwayat_pengaduan')
          .select('status, tanggal_pengaduan, catatan')
          .eq('id_pengaduan', d.idPengaduan!)
          .order('tanggal_pengaduan', ascending: true);

      return List<Map<String, dynamic>>.from(hasil);
    } catch (e) {
      debugPrint('Gagal mengambil riwayat pengaduan: $e');
      return [];
    }
  }

  // ======================================================
  // STATUS AKTIF
  // ======================================================

  int get _statusAktif {
    switch (d.status) {
      case StatusPengaduan.ditugaskan:
      case StatusPengaduan.menunggu:
        return 0;
      case StatusPengaduan.proses:
        return 1;
      case StatusPengaduan.selesai:
        return 2;
    }
  }

  bool get _sudahSelesai {
    return d.status == StatusPengaduan.selesai;
  }

  // ======================================================
  // FORMAT TANGGAL
  // ======================================================

  String _formatTanggal(String? tanggal) {
    if (tanggal == null || tanggal.isEmpty) return '';

    final parsed = DateTime.tryParse(tanggal);
    if (parsed == null) return '';

    final waktu = parsed.toLocal();

    final hari = waktu.day.toString().padLeft(2, '0');
    final bulan = waktu.month.toString().padLeft(2, '0');
    final tahun = waktu.year.toString();

    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');

    return '$hari-$bulan-$tahun • $jam:$menit';
  }

  // ======================================================
  // BUILD UTAMA
  // ======================================================

  @override
  Widget build(BuildContext context) {
    if (d.status == StatusPengaduan.proses ||
        d.status == StatusPengaduan.selesai) {
      return _buildLihatSaja(context);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(30, 40, 30, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(context),
              const SizedBox(height: 38),
              _buildCard(),
              _buildRiwayatTimeline(),
              const SizedBox(height: 20),
              if (!_sudahSelesai) _buildButton(context),
            ],
          ),
        ),
      ),
    );
  }

  // ======================================================
  // FOTO BUKTI
  // ======================================================

  Widget _buildFoto({
    required double height,
    required double width,
    double radius = 8,
  }) {
    return FutureBuilder<String?>(
      future: _fotoFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return Container(
            height: height,
            width: width,
            decoration: BoxDecoration(
              color: kotakHijau,
              borderRadius: BorderRadius.circular(radius),
            ),
            alignment: Alignment.center,
            child: const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: navy,
              ),
            ),
          );
        }

        final url = snapshot.data;

        if (url == null || url.isEmpty) {
          return _placeholderFoto(height, width, radius);
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Image.network(
            url,
            height: height,
            width: width,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) {
              return _placeholderFoto(height, width, radius);
            },
          ),
        );
      },
    );
  }

  Widget _placeholderFoto(
    double height,
    double width,
    double radius,
  ) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: const Color(0xFFD9D2C6),
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_outlined,
        size: 30,
        color: Color(0xFF8E8678),
      ),
    );
  }

  // ======================================================
  // TAMPILAN PROSES / SELESAI
  // ======================================================

  Widget _buildLihatSaja(BuildContext context) {
    final warnaStatus =
        d.status == StatusPengaduan.selesai
            ? warnaSelesai
            : warnaProses;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                14, 18, 14, 18,
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () =>
                        Navigator.maybePop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: navy,
                    ),
                  ),
                  const Text(
                    'Detail Pengaduan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: cardBg,
                        border: Border.all(color: lihatBorder),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: const BoxDecoration(
                                  color: lihatIcon,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: JenisBarangIcon(
                                  jenis: d.jenis,
                                  size: 24,
                                  color: navy,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      d.judul,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight:
                                            FontWeight.bold,
                                        color: navy,
                                      ),
                                    ),
                                    Text(
                                      d.kategori,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    Text(
                                      d.tanggal,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: warnaStatus,
                                  borderRadius:
                                      BorderRadius.circular(15),
                                ),
                                child: Text(
                                  d.status.label,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 25),
                          const Text(
                            'Informasi Pengaduan',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: navy,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _barisLihat('Kategori:', d.kategori),
                          const SizedBox(height: 10),
                          _barisLihat('Lokasi:', d.lokasi),
                          const SizedBox(height: 10),
                          _barisLihat(
                            'Deskripsi:',
                            d.deskripsi.replaceAll('\n', ' '),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Foto Bukti:',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: navy,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildFoto(
                            height: 120,
                            width: 150,
                            radius: 8,
                          ),
                          const SizedBox(height: 15),
                          _buildIdentitasPengirim(),
                        ],
                      ),
                    ),

                    // TIMELINE STATUS PROSES DAN SELESAI
                    _buildRiwayatTimeline(),

                    const SizedBox(height: 20),

                    // PROSES MASIH BISA DIUBAH, SELESAI TIDAK
                    if (!_sudahSelesai) _buildButton(context),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ======================================================
  // TIMELINE RIWAYAT PENGADUAN
  // ======================================================

  Widget _buildRiwayatTimeline() {
    final daftarStatus = [
      {
        'status': 'Menunggu',
        'judul': 'Menunggu',
        'deskripsi': 'Menunggu petugas menangani pengaduan',
      },
      {
        'status': 'Proses',
        'judul': 'Proses',
        'deskripsi': 'Pengaduan sedang diproses',
      },
      {
        'status': 'Selesai',
        'judul': 'Selesai',
        'deskripsi': 'Pengaduan selesai ditangani',
      },
    ];

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _riwayatFuture,
      builder: (context, snapshot) {
        final semuaRiwayat = snapshot.data ?? [];

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 18),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: cardBg,
            border: Border.all(color: cardBorder),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Riwayat Pengaduan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              const SizedBox(height: 18),

              if (snapshot.connectionState ==
                  ConnectionState.waiting)
                const Center(
                  child: CircularProgressIndicator(
                    color: navy,
                    strokeWidth: 2,
                  ),
                )
              else if (snapshot.hasError)
                const Text(
                  'Gagal memuat riwayat pengaduan.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.red,
                  ),
                )
              else
                ...List.generate(daftarStatus.length, (index) {
                  final item = daftarStatus[index];
                  final namaStatus = item['status']!;

                  final riwayatStatus =
                      semuaRiwayat.where((r) {
                    return (r['status'] ?? '')
                            .toString()
                            .trim()
                            .toLowerCase() ==
                        namaStatus.toLowerCase();
                  }).toList();

                  final riwayatTerakhir =
                      riwayatStatus.isNotEmpty
                          ? riwayatStatus.last
                          : null;

                  final sudahDilalui =
                      index <= _statusAktif ||
                      riwayatTerakhir != null;

                  final sedangAktif = index == _statusAktif;

                  final warna = !sudahDilalui
                      ? Colors.grey.shade400
                      : (sedangAktif
                          ? warnaProses
                          : warnaSelesai);

                  final tanggal = _formatTanggal(
                    riwayatTerakhir?['tanggal_pengaduan']
                        ?.toString(),
                  );

                  final catatan =
                      (riwayatTerakhir?['catatan'] ?? '')
                          .toString()
                          .trim();

                  return Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 28,
                        child: Column(
                          children: [
                            Container(
                              width: 23,
                              height: 23,
                              decoration: BoxDecoration(
                                color: sudahDilalui
                                    ? warna
                                    : Colors.transparent,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: warna,
                                  width: 2,
                                ),
                              ),
                              child: sudahDilalui
                                  ? const Icon(
                                      Icons.check,
                                      size: 15,
                                      color: Colors.white,
                                    )
                                  : null,
                            ),
                            if (index != 2)
                              Container(
                                width: 2,
                                height: 75,
                                color: index < _statusAktif
                                    ? warnaSelesai
                                    : Colors.grey.shade300,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(
                            bottom: 22,
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['judul']!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: sudahDilalui
                                      ? navy
                                      : Colors.black45,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item['deskripsi']!,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.black54,
                                ),
                              ),
                              if (tanggal.isNotEmpty) ...[
                                const SizedBox(height: 5),
                                Text(
                                  tanggal,
                                  style: const TextStyle(
                                    fontSize: 9,
                                    color: Colors.black45,
                                  ),
                                ),
                              ],
                              if (catatan.isNotEmpty) ...[
                                const SizedBox(height: 7),
                                Container(
                                  width: double.infinity,
                                  padding:
                                      const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    color: kotakHijau,
                                    borderRadius:
                                        BorderRadius.circular(7),
                                  ),
                                  child: Text(
                                    catatan,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: textDark,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  // ======================================================
  // BARIS INFORMASI LIHAT SAJA
  // ======================================================

  Widget _barisLihat(String label, String isi) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 75,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
        ),
        Expanded(
          child: Text(
            isi.isEmpty ? '-' : isi,
            style: const TextStyle(
              fontSize: 9,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  // ======================================================
  // TOP BAR
  // ======================================================

  Widget _buildTopBar(BuildContext context) {
    return SizedBox(
      height: 30,
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.maybePop(context),
            child: const Icon(
              Icons.arrow_back,
              size: 28,
              color: navy,
            ),
          ),
          const SizedBox(width: 16),
          const Text(
            'Detail Laporan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: navy,
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // KARTU INFORMASI PENGADUAN
  // ======================================================

  Widget _buildCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: cardBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(),
          const SizedBox(height: 7),
          Container(
            height: 1,
            margin: const EdgeInsets.only(right: 13),
            color: const Color(0xFFC9D5D5),
          ),
          const SizedBox(height: 11),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              25, 0, 14, 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Informasi Pengaduan',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 10),
                _row('Kategori :', d.kategori),
                const SizedBox(height: 8),
                _row('Lokasi :', d.lokasi),
                const SizedBox(height: 8),
                _row('Deskripsi :', d.deskripsi),
                const SizedBox(height: 14),
                _buildFotoBaris(),
                const SizedBox(height: 26),
                _buildIdentitasPengirim(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 7, 14, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 51,
            height: 51,
            decoration: const BoxDecoration(
              color: iconCircle,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: JenisBarangIcon(
              jenis: d.jenis,
              size: 30,
              color: glyphNavy,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: SizedBox(
              height: 51,
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      d.judul,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: blue,
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              d.kategori,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF1A1A1A),
                                height: 1.1,
                              ),
                            ),
                            Text(
                              d.tanggal,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A1A1A),
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        constraints: const BoxConstraints(
                          minWidth: 68,
                        ),
                        height: 19,
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 8,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius:
                              BorderRadius.circular(10),
                          border: Border.all(
                            color: badgeBorder,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          d.status.label,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: badgeText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String t) {
    return Text(
      t,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: labelBlue,
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 64,
          child: _label(label),
        ),
        Expanded(
          child: Text(
            value.isEmpty ? '-' : value,
            style: const TextStyle(
              fontSize: 12,
              color: textDark,
              height: 1.15,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFotoBaris() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 77,
          child: _label('Foto Bukti :'),
        ),
        _buildFoto(
          height: 81,
          width: 140,
          radius: 11,
        ),
      ],
    );
  }

  // ======================================================
  // BUTTON UBAH STATUS
  // ======================================================

  Widget _buildButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 38,
      decoration: BoxDecoration(
        color: blue,
        borderRadius: BorderRadius.circular(7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 4,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(7),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => UbahStatus(data: d),
              ),
            );

            if (!mounted) return;

            setState(() {
              _riwayatFuture = _ambilRiwayat();
            });
          },
          child: const Center(
            child: Text(
              'Ubah Status Pengaduan',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
