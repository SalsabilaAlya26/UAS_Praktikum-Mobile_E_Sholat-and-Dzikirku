import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  bool _agree = true;
  bool _loading = false;

  bool _obscurePass = true;
  bool _obscureConfirm = true;

  final AuthService _auth = AuthService();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_name.text.isEmpty || _email.text.isEmpty || _pass.text.isEmpty) {
      _showError("Semua field harus diisi!");
      return;
    }

    if (_pass.text.length < 6) {
      _showError("Password minimal 6 karakter.");
      return;
    }

    if (_pass.text != _confirm.text) {
      _showError("Konfirmasi password tidak cocok.");
      return;
    }

    if (!_agree) {
      _showError("Kamu harus menyetujui ketentuan penggunaan.");
      return;
    }

    setState(() => _loading = true);

    try {
      final user = await _auth.register(_email.text, _pass.text);

      if (user != null) {
        // ⬇⬇⬇ REVISI UTAMA DI SINI ⬇⬇⬇
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LoginPage()),
        );
      }
    } catch (e) {
      _showError("Gagal mendaftar. Email mungkin sudah digunakan.");
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.pink.shade300,
        content: Text(
          msg,
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(
      colors: [Color(0xFFFFF6F8), Colors.white],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 22),
              child: Column(
                children: [
                  Row(
                    children: [
                      BackButton(color: Color(0xFF6A2C3A)),
                    ],
                  ),

                  SizedBox(height: 10),

                  // Card Container
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 12,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          "Buat Akun",
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF6A2C3A),
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          "Daftar untuk menyimpan progress ibadahmu",
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),

                        SizedBox(height: 16),

                        // NAMA
                        TextField(
                          controller: _name,
                          decoration: InputDecoration(
                            prefixIcon:
                                Icon(Icons.person_outline, color: Color(0xFFDB4C8A)),
                            hintText: 'Nama lengkap',
                          ),
                        ),

                        SizedBox(height: 12),

                        // EMAIL
                        TextField(
                          controller: _email,
                          decoration: InputDecoration(
                            prefixIcon:
                                Icon(Icons.email_outlined, color: Color(0xFFDB4C8A)),
                            hintText: 'Email',
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),

                        SizedBox(height: 12),

                        // PASSWORD
                        TextField(
                          controller: _pass,
                          obscureText: _obscurePass,
                          decoration: InputDecoration(
                            prefixIcon:
                                Icon(Icons.lock_outline, color: Color(0xFFDB4C8A)),
                            hintText: 'Password',
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePass
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey,
                              ),
                              onPressed: () =>
                                  setState(() => _obscurePass = !_obscurePass),
                            ),
                          ),
                        ),

                        SizedBox(height: 12),

                        // KONFIRMASI PASSWORD
                        TextField(
                          controller: _confirm,
                          obscureText: _obscureConfirm,
                          decoration: InputDecoration(
                            prefixIcon: Icon(Icons.lock, color: Color(0xFFDB4C8A)),
                            hintText: 'Konfirmasi Password',
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Colors.grey,
                              ),
                              onPressed: () =>
                                  setState(() => _obscureConfirm = !_obscureConfirm),
                            ),
                          ),
                        ),

                        SizedBox(height: 14),

                        // CHECKBOX AGREE
                        Row(
                          children: [
                            Checkbox(
                              value: _agree,
                              activeColor: Color(0xFFDB4C8A),
                              onChanged: (val) {
                                setState(() => _agree = val ?? false);
                              },
                            ),
                            Expanded(
                              child: Text(
                                "Saya setuju dengan ketentuan penggunaan aplikasi",
                                style:
                                    TextStyle(fontSize: 12, color: Colors.grey[700]),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 12),

                        // REGISTER BUTTON
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _register,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFFDB4C8A),
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 14),
                              elevation: 6,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _loading
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'Register',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 18),

                  // TEXT TO LOGIN
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Sudah punya akun? ", style: TextStyle(color: Colors.grey[700])),
                      GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => LoginPage()),
                        ),
                        child: Text(
                          "Login",
                          style: TextStyle(
                            color: Color(0xFFDB4C8A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
