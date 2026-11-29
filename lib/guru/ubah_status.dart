
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';

import 'daftar_tugas.dart';
import 'konfirmasi.dart';

/// Halaman Ubah Status Laporan (Petugas)
class UbahStatus extends StatefulWidget {
  final Pengaduan? data;

  const UbahStatus({super.key, this.data});

  @override
  State<UbahStatus> createState() => _PetugasUbahStatusPageState();
}

class _PetugasUbahStatusPageState extends State<UbahStatus> {
  static const Color navy = Color(0xFF243A9B);
  static const Color navyButton = Color(0xFF22348B);
  static const Color blue = Color(0xFF3368A0);
  static const Color labelBlue = Color(0xFF2F63A0);
  static const Color glyphNavy = Color(0xFF1F3A8F);
  static const Color cardBg = Color(0xFFF0F6F6);
  static const Color cardBorder = Color(0xFFC4D4D4);
  static const Color iconCircle = Color(0xFFB0CFDF);
  static const Color badgeBg = Color(0xFFA9CCE0);
  static const Color badgeBorder = Color(0xFF4F7DAF);
  static const Color badgeText = Color(0xFF2F5F9E);
  static const Color radioOff = Color(0xFFEDEFE3);
  static const Color radioOffBorder = Color(0xFFCFD4C8);
  static const Color radioOn = Color(0xFF5B86B5);

  final TextEditingController _tanggapanController =
      TextEditingController();

  int _selected = 1;
  bool _menyimpan = false;

  // FOTO
  XFile? _fotoBukti;
  Uint8List? _previewFoto;
  bool _mengambilFoto = false;

  final ImagePicker _picker = ImagePicker();

  static const _opsi = [
    ['Menunggu', 'Menunggu penanganan'],
    ['Proses', 'Sedang dalam penanganan'],
    ['Selesai', 'Masalah telah ditangani'],
  ];

  static const _teksHasil = ['Menunggu', 'Proses', 'Selesai'];

  @override
  void dispose() {
    _tanggapanController.dispose();
    super.dispose();
  }

  // ================= AMBIL FOTO =================

  Future<void> _ambilFoto() async {
    if (_mengambilFoto || _menyimpan) return;

    setState(() {
      _mengambilFoto = true;
    });

    try {
      final XFile? foto = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (foto != null) {
        final Uint8List bytes = await foto.readAsBytes();

        if (!mounted) return;

        setState(() {
          _fotoBukti = foto;
          _previewFoto = bytes;
        });

        debugPrint('===== FOTO BERHASIL DIPILIH =====');
        debugPrint('Nama foto: ${foto.name}');
        debugPrint('Ukuran foto: ${bytes.length} bytes');
        debugPrint('Mime type: ${foto.mimeType}');
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _mengambilFoto = false;
        });
      }
    }
  }

  // =======================================================
  // SIMPAN STATUS KE SUPABASE
  // =======================================================

  Future<void> _simpanStatus() async {
    if (_menyimpan) return;

    final d = widget.data;

    if (d == null || d.idPengaduan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'ID pengaduan tidak ditemukan. Silakan buka laporan dari daftar tugas.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _menyimpan = true;
    });

    try {
      final supabase = Supabase.instance.client;

      final statusBaru = _opsi[_selected][0];
      final tanggapan = _tanggapanController.text.trim();

      String? fotoBase64;
      String? contentType;

      // MENYIAPKAN FOTO
      if (_previewFoto != null && _fotoBukti != null) {
        if (_previewFoto!.length > 5 * 1024 * 1024) {
          throw Exception('Ukuran foto maksimal 5 MB.');
        }

        fotoBase64 = base64Encode(_previewFoto!);

        contentType = _fotoBukti!.mimeType ?? 'image/jpeg';

        if (![
          'image/jpeg',
          'image/png',
          'image/webp',
        ].contains(contentType)) {
          contentType = 'image/jpeg';
        }
      }

      // ===== DEBUG SEBELUM DIKIRIM =====

      debugPrint('');
      debugPrint('================================');
      debugPrint('       CEK FOTO SEBELUM KIRIM');
      debugPrint('================================');
      debugPrint('ID Pengaduan: ${d.idPengaduan}');
      debugPrint('Status baru: $statusBaru');
      debugPrint('Foto dipilih: ${_fotoBukti != null}');
      debugPrint('Preview tersedia: ${_previewFoto != null}');
      debugPrint(
        'Ukuran foto: ${_previewFoto?.length ?? 0} bytes',
      );
      debugPrint(
        'Base64 tersedia: ${fotoBase64 != null}',
      );
      debugPrint(
        'Panjang Base64: ${fotoBase64?.length ?? 0}',
      );
      debugPrint('Content Type: $contentType');
      debugPrint('================================');

      // ===== KIRIM KE EDGE FUNCTION =====

      final response = await supabase.functions.invoke(
        'ubah-status-laporan-petugas',
        body: {
          'id_pengaduan': d.idPengaduan,
          'status': statusBaru,
          'catatan': tanggapan.isEmpty ? null : tanggapan,
          'bukti_base64': fotoBase64,
          'bukti_content_type': contentType,
        },
      );

      final hasil = response.data;

      // ===== DEBUG HASIL SERVER =====

      debugPrint('');
      debugPrint('================================');
      debugPrint('       RESPONSE DARI SERVER');
      debugPrint('================================');
      debugPrint('HTTP Status: ${response.status}');
      debugPrint('Response: $hasil');

      if (hasil is Map) {
        debugPrint('Success: ${hasil['success']}');
        debugPrint('Pesan: ${hasil['message']}');
        debugPrint('Bukti Path: ${hasil['bukti_path']}');
      }

      debugPrint('================================');

      // ===== CEK HASIL SERVER =====

      if (response.status != 200 ||
          hasil is! Map ||
          hasil['success'] != true) {
        final pesan = hasil is Map
            ? hasil['message']?.toString()
            : null;

        throw Exception(
          pesan ?? 'Gagal menyimpan perubahan status laporan.',
        );
      }

      // Foto dipilih, tetapi server tidak mengembalikan path.
      // Jangan kirim ulang otomatis karena status mungkin sudah tersimpan.
      if (_fotoBukti != null &&
          (hasil['bukti_path'] == null ||
              hasil['bukti_path'].toString().isEmpty)) {
        throw Exception(
          'Status berhasil diproses, tetapi bukti foto belum tersimpan. '
          'Periksa Debug Console dan data Supabase sebelum mencoba lagi.',
        );
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PetugasKonfirmasiPage(
            statusBaru: _teksHasil[_selected],
          ),
        ),
      );
    } on FunctionException catch (e) {
      debugPrint('===== FUNCTION EXCEPTION =====');
      debugPrint('Status: ${e.status}');
      debugPrint('Details: ${e.details}');
      debugPrint('Reason: ${e.reasonPhrase}');

      if (!mounted) return;

      final detail = e.details;
      String pesan = 'Terjadi kesalahan saat menghubungi server.';

      if (detail is Map && detail['message'] != null) {
        pesan = detail['message'].toString();
      } else if (detail != null) {
        pesan = detail.toString();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pesan),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      debugPrint('===== ERROR SIMPAN STATUS =====');
      debugPrint(e.toString());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _menyimpan = false;
        });
      }
    }
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    final d = widget.data ?? Pengaduan.contohDesain;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(30, 40, 30, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTopBar(context),
                        const SizedBox(height: 34),
                        _buildSummaryCard(d),
                        const SizedBox(height: 34),
                        const Text(
                          'Pilih Status Baru',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: navy,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _buildOptions(),
                        const SizedBox(height: 28),
                        const Text(
                          'Bukti Penyelesaian Tugas',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: navy,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildBukti(),
                        const SizedBox(height: 28),
                        _buildSaveButton(),
                      ],
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 135,
                    child: CustomPaint(
                      painter: _WavePainter(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= TOP BAR =================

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
            'Ubah Status Laporan',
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

  // ================= KARTU RINGKASAN =================

  Widget _buildSummaryCard(Pengaduan d) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: iconCircle,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: JenisBarangIcon(
              jenis: d.jenis,
              size: 28,
              color: glyphNavy,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: SizedBox(
              height: 48,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(10),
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

  // ================= PILIH STATUS =================

  Widget _buildOptions() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cardBorder, width: 1),
      ),
      child: Column(
        children: List.generate(_opsi.length, (i) {
          return Column(
            children: [
              _optionRow(i),
              if (i != _opsi.length - 1)
                Container(
                  height: 1,
                  margin: const EdgeInsets.only(
                    left: 60,
                    right: 12,
                  ),
                  color: const Color(0xFFC8D3D3),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _optionRow(int i) {
    final selected = i == _selected;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _menyimpan
          ? null
          : () => setState(() => _selected = i),
      child: SizedBox(
        height: 60,
        child: Padding(
          padding: const EdgeInsets.only(
            left: 14,
            right: 12,
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: selected ? radioOn : radioOff,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? blue : radioOffBorder,
                    width: 1,
                  ),
                ),
                alignment: Alignment.center,
                child: selected
                    ? const Icon(
                        Icons.check,
                        size: 19,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _opsi[i][0],
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: labelBlue,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _opsi[i][1],
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2A2A2A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= BUKTI PENYELESAIAN =================

  Widget _buildBukti() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tanggapan',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: labelBlue,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 30,
            child: TextField(
              controller: _tanggapanController,
              enabled: !_menyimpan,
              style: const TextStyle(fontSize: 11),
              textAlignVertical: TextAlignVertical.center,
              decoration: InputDecoration(
                hintText: 'Tulis tanggapan atau solusi untuk siswa',
                hintStyle: const TextStyle(
                  fontSize: 10.5,
                  color: Color(0xFF555555),
                ),
                filled: true,
                fillColor: const Color(0xFFE4EEEE),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 0,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(
                    color: Color(0xFFD0DCDC),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: blue),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Upload Foto Bukti (opsional)',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: labelBlue,
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _mengambilFoto || _menyimpan
                ? null
                : _ambilFoto,
            child: CustomPaint(
              painter: _DashedRRectPainter(
                color: const Color(0xFF8FA5A5),
                radius: 6,
              ),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(
                  minHeight: 104,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F1F0),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: _mengambilFoto
                    ? const SizedBox(
                        height: 104,
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : _previewFoto != null
                        ? Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.memory(
                                    _previewFoto!,
                                    width: double.infinity,
                                    height: 180,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 5),
                                    const Text(
                                      'Foto berhasil dipilih',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    GestureDetector(
                                      onTap: _menyimpan
                                          ? null
                                          : () {
                                              setState(() {
                                                _fotoBukti = null;
                                                _previewFoto = null;
                                              });
                                            },
                                      child: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                        size: 22,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Ketuk untuk mengambil foto ulang',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox(
                            height: 104,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.photo_camera_outlined,
                                  size: 22,
                                  color: Color(0xFF222222),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Pilih Foto',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF222222),
                                  ),
                                ),
                              ],
                            ),
                          ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= TOMBOL SIMPAN =================

  Widget _buildSaveButton() {
    return Container(
      width: double.infinity,
      height: 42,
      decoration: BoxDecoration(
        color: navyButton,
        borderRadius: BorderRadius.circular(8),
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
          borderRadius: BorderRadius.circular(8),
          onTap: _menyimpan ? null : _simpanStatus,
          child: Center(
            child: _menyimpan
                ? const SizedBox(
                    width: 21,
                    height: 21,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Simpan',
                    style: TextStyle(
                      fontSize: 14,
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

// ======================================================================
// GARIS PUTUS-PUTUS
// ======================================================================

class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedRRectPainter({
    required this.color,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );

    const dash = 4.0;
    const gap = 3.0;

    for (final metric in path.computeMetrics()) {
      double d = 0;

      while (d < metric.length) {
        final end = (d + dash).clamp(0, metric.length).toDouble();
        canvas.drawPath(
          metric.extractPath(d, end),
          paint,
        );
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter old) =>
      old.color != color || old.radius != radius;
}

// ======================================================================
// GELOMBANG BAWAH
// ======================================================================

class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final light = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.30)
      ..cubicTo(
        w * 0.20,
        h * 0.25,
        w * 0.35,
        h * 0.45,
        w * 0.50,
        h * 0.40,
      )
      ..cubicTo(
        w * 0.65,
        h * 0.35,
        w * 0.80,
        h * 0.00,
        w,
        h * 0.12,
      )
      ..lineTo(w, h)
      ..close();

    final dark = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.12)
      ..cubicTo(
        w * 0.12,
        h * 0.00,
        w * 0.28,
        h * 0.10,
        w * 0.40,
        h * 0.42,
      )
      ..cubicTo(
        w * 0.52,
        h * 0.72,
        w * 0.75,
        h * 0.75,
        w,
        h * 0.55,
      )
      ..lineTo(w, h)
      ..close();

    canvas.drawPath(
      light,
      Paint()..color = const Color(0xFF66A5C2),
    );

    canvas.drawPath(
      dark,
      Paint()..color = const Color(0xFF3753A0),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
