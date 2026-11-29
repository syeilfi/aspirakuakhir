
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../siswa/dashboard_siswa.dart';
import '../admin/dashboard_admin.dart';
import '../guru/dashboard_guru.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginScreen> {
  final TextEditingController usernameController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  final FocusNode usernameFocus = FocusNode();
  final FocusNode passwordFocus = FocusNode();

  bool sembunyikanPassword = true;
  bool sedangLogin = false;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    usernameFocus.dispose();
    passwordFocus.dispose();
    super.dispose();
  }

  void bersihkanPassword() {
    passwordController.clear();
    passwordFocus.requestFocus();
  }

  Future<void> login() async {
    final String username = usernameController.text.trim();
    final String password = passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username dan kata sandi harus diisi'),
        ),
      );
      return;
    }

    if (sedangLogin) return;

    setState(() {
      sedangLogin = true;
    });

    final supabase = Supabase.instance.client;

    try {
      final response = await supabase.functions.invoke(
        'login-username',
        body: {
          'username': username,
          'password': password,
        },
      );

      final data = response.data;

      if (data is! Map) {
        throw Exception('Respons login tidak valid');
      }

      final refreshToken = data['refresh_token'];
      final akun = data['akun'];

      if (refreshToken == null || akun is! Map) {
        throw Exception(
          data['message'] ?? 'Login gagal',
        );
      }

      await supabase.auth.setSession(
        refreshToken.toString(),
      );

      final String role =
          akun['role'].toString().trim().toLowerCase();

      if (!mounted) return;

      if (role == 'siswa') {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => const DashboardSiswa(),
    ),
  );
} else if (role == 'admin') {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => const DashboardAdmin(),
    ),
  );
} else if (role == 'petugas' || role == 'guru') {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => const DashboardGuru(),
    ),
  );
} else {
  await supabase.auth.signOut();

  if (!mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Role akun tidak dikenali: $role'),
    ),
  );

  passwordController.clear();
  usernameFocus.requestFocus();
}
    } on FunctionException catch (e) {
      if (!mounted) return;

      String pesan = 'Login gagal. Periksa username dan password.';

      final details = e.details;

      if (details is Map && details['message'] != null) {
        pesan = details['message'].toString();
      }

      passwordController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pesan),
          backgroundColor: Colors.red,
        ),
      );

      usernameFocus.requestFocus();
    } on AuthException catch (e) {
      if (!mounted) return;

      passwordController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Autentikasi gagal: ${e.message}'),
          backgroundColor: Colors.red,
        ),
      );

      usernameFocus.requestFocus();
    } catch (e) {
      if (!mounted) return;

      passwordController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Colors.red,
        ),
      );

      usernameFocus.requestFocus();
    } finally {
      if (mounted) {
        setState(() {
          sedangLogin = false;
        });
      }
    }
  }

  InputDecoration gayaInput(
    String hint,
    IconData ikon, {
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 12,
        color: Colors.black87,
      ),
      prefixIcon: Icon(
        ikon,
        size: 20,
        color: Colors.black87,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF1F5F4),
      contentPadding: const EdgeInsets.symmetric(vertical: 0),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Colors.black87,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Color(0xFF22348B),
          width: 1,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double lebar = MediaQuery.of(context).size.width;
    final double tinggi = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: GelombangBawah(),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: lebar * 0.5,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 40),
                  const Text(
                    'Masuk untuk melanjutkan',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF5FA0BF),
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    height: 40,
                    child: TextField(
                      controller: usernameController,
                      focusNode: usernameFocus,
                      enabled: !sedangLogin,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(fontSize: 12),
                      decoration: gayaInput(
                        'Username',
                        Icons.person_outline,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 40,
                    child: TextField(
                      controller: passwordController,
                      focusNode: passwordFocus,
                      enabled: !sedangLogin,
                      obscureText: sembunyikanPassword,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => login(),
                      style: const TextStyle(fontSize: 12),
                      decoration: gayaInput(
                        'Kata Sandi',
                        Icons.lock_outline,
                        suffix: IconButton(
                          icon: Icon(
                            sembunyikanPassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 20,
                            color: Colors.black87,
                          ),
                          onPressed: () {
                            setState(() {
                              sembunyikanPassword =
                                  !sembunyikanPassword;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: ElevatedButton(
                      onPressed: sedangLogin ? null : login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF22348B),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                            const Color(0xFF22348B)
                                .withValues(alpha: 0.6),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: sedangLogin
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  SizedBox(height: tinggi * 0.12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GelombangBawah extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final biruMuda = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.94)
      ..cubicTo(
        w * 0.15, h * 0.95,
        w * 0.30, h * 0.92,
        w * 0.45, h * 0.875,
      )
      ..cubicTo(
        w * 0.58, h * 0.84,
        w * 0.72, h * 0.82,
        w * 0.85, h * 0.835,
      )
      ..cubicTo(
        w * 0.92, h * 0.845,
        w * 0.96, h * 0.86,
        w, h * 0.875,
      )
      ..lineTo(w, h)
      ..close();

    final biruTua = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.985)
      ..cubicTo(
        w * 0.18, h * 0.985,
        w * 0.30, h * 0.955,
        w * 0.48, h * 0.91,
      )
      ..cubicTo(
        w * 0.62, h * 0.875,
        w * 0.75, h * 0.855,
        w * 0.88, h * 0.875,
      )
      ..cubicTo(
        w * 0.94, h * 0.885,
        w * 0.97, h * 0.895,
        w, h * 0.905,
      )
      ..lineTo(w, h)
      ..close();

    canvas.drawPath(
      biruMuda,
      Paint()..color = const Color(0xFF66A5C2),
    );

    canvas.drawPath(
      biruTua,
      Paint()..color = const Color(0xFF3753A0),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
