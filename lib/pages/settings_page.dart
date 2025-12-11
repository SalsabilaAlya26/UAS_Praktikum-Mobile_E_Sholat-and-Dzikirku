import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import 'welcome_page.dart';

class SettingsPage extends StatefulWidget {
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final AuthService _auth = AuthService();

  String userName = "";
  String userEmail = "";

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = _auth.currentUser;
    if (user != null) {
      setState(() {
        userName = user.displayName ?? "Pengguna Baru";
        userEmail = user.email ?? "-";
      });
    }
  }

  // 🌸 POPUP UPDATE NAMA
  void _showEditNamePopup() {
    TextEditingController nameController =
        TextEditingController(text: userName);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text("Ubah Nama", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: nameController,
          decoration: InputDecoration(
            labelText: "Nama Baru",
            labelStyle: TextStyle(color: Color(0xFFDB4C8A)),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFFDB4C8A)),
            ),
          ),
        ),
        actions: [
          TextButton(
            child: Text("Batal", style: TextStyle(color: Colors.grey)),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFDB4C8A),
              foregroundColor: Colors.white,
            ),
            child: Text("Simpan"),
            onPressed: () async {
              try {
                final user = _auth.currentUser;
                await user?.updateDisplayName(nameController.text.trim());
                await user?.reload();
                _loadUser();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Nama berhasil diperbarui!"),
                    backgroundColor: Color(0xFFDB4C8A),
                  ),
                );
              } catch (e) {
                print(e);
              }
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  // 🌸 POPUP GANTI PASSWORD
  void _showChangePasswordPopup() {
    TextEditingController passController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text("Ganti Password", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: passController,
          obscureText: true,
          decoration: InputDecoration(
            labelText: "Password Baru",
            labelStyle: TextStyle(color: Color(0xFFDB4C8A)),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFFDB4C8A)),
            ),
          ),
        ),
        actions: [
          TextButton(
            child: Text("Batal", style: TextStyle(color: Colors.grey)),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFDB4C8A),
              foregroundColor: Colors.white,
            ),
            child: Text("Ubah"),
            onPressed: () async {
              try {
                final user = _auth.currentUser;
                await user?.updatePassword(passController.text.trim());
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Password berhasil diubah!"),
                    backgroundColor: Color(0xFFDB4C8A),
                  ),
                );
              } catch (e) {
                print("ERROR change pass: $e");
              }
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  // 🌸 POPUP ABOUT APP
  void _showAboutApp() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Tentang Aplikasi",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Text(
          "Aplikasi Shalat & Dzikirku membantu pengguna dalam:\n\n"
          "• Mengingat waktu sholat\n"
          "• Menggunakan tasbih digital\n"
          "• Membaca doa harian\n"
          "• Menyimpan progress ibadah\n\n"
          "Dibuat dengan ❤️ oleh Salsabila.",
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            child: Text("Tutup", style: TextStyle(color: Color(0xFFDB4C8A))),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
    );
  }

  Future<void> _logout() async {
    await _auth.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => WelcomePage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(
      colors: [Color(0xFFFFE6EF), Color(0xFFFFF9FB)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                // 🌸 HEADER
                Text(
                  "Profil & Pengaturan",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6A2C3A),
                  ),
                ),
                SizedBox(height: 20),

                // 🌸 AVATAR
                CircleAvatar(
                  radius: 50,
                  backgroundImage:
                      AssetImage('assets/images/welcome_placeholder.png'),
                ),

                SizedBox(height: 10),

                Text(
                  userName,
                  style: GoogleFonts.poppins(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6A2C3A),
                  ),
                ),
                Text(
                  userEmail,
                  style: GoogleFonts.poppins(
                    color: Colors.grey[700],
                  ),
                ),

                SizedBox(height: 30),

                // 🌸 MENU LIST CARD
                _menuItem(
                  icon: Icons.person_rounded,
                  title: "Ubah Nama Pengguna",
                  onTap: _showEditNamePopup,
                ),

                _menuItem(
                  icon: Icons.lock_rounded,
                  title: "Ganti Password",
                  onTap: _showChangePasswordPopup,
                ),

                _menuItem(
                  icon: Icons.info_outline_rounded,
                  title: "Tentang Aplikasi",
                  onTap: _showAboutApp,
                ),

                _menuItem(
                  icon: Icons.logout_rounded,
                  title: "Logout",
                  onTap: _logout,
                  color: Color(0xFFDB4C8A),
                ),

                SizedBox(height: 30),

                Text(
                  "✨ Versi 1.0.0 - Shalat & Dzikirku",
                  style:
                      GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 🌸 TEMPLATE ITEM MENU
  Widget _menuItem({required IconData icon, required String title, required VoidCallback onTap, Color? color}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.96),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 4),
              )
            ],
          ),
          child: Row(
            children: [
              Icon(icon, color: color ?? Color(0xFF6A2C3A), size: 26),
              SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6A2C3A),
                  ),
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 16, color: Colors.grey[600]),
            ],
          ),
        ),
      ),
    );
  }
}
