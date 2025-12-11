import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

// Pages
import 'tasbih_page.dart';
import 'doa_page.dart';
import 'reminder_page.dart';
import 'note_page.dart';
import 'tracker_page.dart';
import 'settings_page.dart';
import 'report_page.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  User? user = FirebaseAuth.instance.currentUser;

  String? ayat;
  String? arti;
  String? surahInfo;

  bool _mounted = true;

  @override
  void initState() {
    super.initState();
    fetchRandomAyah();
  }

  @override
  void dispose() {
    _mounted = false;
    super.dispose();
  }

  // =================================================
  // FETCH RANDOM AYAT
  // =================================================
  Future<void> fetchRandomAyah() async {
    try {
      if (_mounted) setState(() => ayat = null);

      final res = await http
          .get(Uri.parse("https://api.alquran.cloud/v1/ayah/random"));
      if (res.statusCode != 200) return;

      final data = jsonDecode(res.body)['data'];
      final ayaNumber = data['number'];

      final transRes = await http.get(
        Uri.parse(
            "https://api.alquran.cloud/v1/ayah/$ayaNumber/id.indonesian"),
      );

      final artiJson = jsonDecode(transRes.body)['data'];

      if (!_mounted) return;

      setState(() {
        ayat = data['text'];
        arti = artiJson['text'];
        surahInfo =
            "${data['surah']['englishName']} • Ayat ${data['numberInSurah']}";
      });
    } catch (e) {
      debugPrint("ERROR AYAT: $e");
    }
  }

  // =================================================
  // QUICK MENU (✅ TANPA KIBLAT)
  // =================================================
  final List<_QuickMenu> quickMenus = [
    _QuickMenu("Tasbih", Icons.brightness_low_rounded, TasbihPage()),
    _QuickMenu("Doa", Icons.menu_book_rounded, DoaPage()),
    _QuickMenu("Reminder", Icons.access_time_rounded, ReminderPage()),
    _QuickMenu("Catatan", Icons.note_alt_rounded, NotePage()),
    _QuickMenu("Tracker", Icons.check_circle_outline_rounded, TrackerPage()),
  ];

  // =================================================
  // HOME BODY
  // =================================================
  Widget homeBody() {
    String displayName =
        user?.displayName ?? user?.email?.split('@')[0] ?? "Pengguna";

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFDCE6), Color(0xFFFFF7F9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Assalamu’alaikum 🌸",
                style: GoogleFonts.sacramento(
                    fontSize: 34, color: Color(0xFF6A2C3A)),
              ),
              Text(
                "Halo, $displayName!",
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700]),
              ),
              SizedBox(height: 22),

              // =============================
              // AYAT CARD
              // =============================
              Container(
                padding: EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 5)),
                  ],
                ),
                child: ayat == null
                    ? Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFFDB4C8A)))
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Ayat Hari Ini 📖",
                                  style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF6A2C3A))),
                              IconButton(
                                icon: Icon(Icons.refresh_rounded,
                                    color: Color(0xFFDB4C8A)),
                                onPressed: fetchRandomAyah,
                              )
                            ],
                          ),
                          SizedBox(height: 10),
                          Text(
                            ayat!,
                            textAlign: TextAlign.right,
                            style: GoogleFonts.amiri(
                                fontSize: 24,
                                height: 1.6,
                                color: Color(0xFF3E1F47)),
                          ),
                          SizedBox(height: 10),
                          Text(arti ?? "",
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.grey[700])),
                          SizedBox(height: 6),
                          Text(surahInfo ?? "",
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Color(0xFFDB4C8A))),
                        ],
                      ),
              ),

              SizedBox(height: 26),

              Text("Menu Cepat",
                  style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6A2C3A))),
              SizedBox(height: 14),

              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: quickMenus.length,
                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        childAspectRatio: 0.85),
                itemBuilder: (_, i) {
                  final item = quickMenus[i];
                  return GestureDetector(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => item.page)),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: Offset(0, 4))
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item.icon,
                              size: 30,
                              color: Color(0xFFDB4C8A)),
                          SizedBox(height: 8),
                          Text(item.title,
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF6A2C3A))),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =================================================
  // MAIN BUILD (✅ HOME - REPORT - SETTING)
  // =================================================
  @override
  Widget build(BuildContext context) {
    final pages = [
      homeBody(),
      ReportPage(),
      SettingsPage(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: Color(0xFFDB4C8A),
        unselectedItemColor: Colors.grey,
        onTap: (i) => setState(() => _selectedIndex = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_rounded), label: "Report"),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings_rounded), label: "Setting"),
        ],
      ),
    );
  }
}

class _QuickMenu {
  final String title;
  final IconData icon;
  final Widget page;
  _QuickMenu(this.title, this.icon, this.page);
}