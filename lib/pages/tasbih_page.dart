// lib/pages/tasbih_page.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';

class TasbihPage extends StatefulWidget {
  @override
  State<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends State<TasbihPage> {
  final AuthService _auth = AuthService();

  int count = 0;
  int mode = 1; // 1 = normal, 2 = set dzikir, 3 = smart

  // Dzikir set (mode 2)
  int dzikirIndex = 0;
  final List<Map<String, dynamic>> dzikirList = [
    {"label": "Subhanallah", "target": 33},
    {"label": "Alhamdulillah", "target": 33},
    {"label": "Allahu Akbar", "target": 34},
  ];

  // Mode 3 — Dzikir List for reference
  final List<Map<String, String>> dzikirReference = [
    {
      "judul": "Subhanallah",
      "arab": "سُبْحَانَ اللهِ",
      "arti": "Maha Suci Allah"
    },
    {
      "judul": "Alhamdulillah",
      "arab": "الْحَمْدُ لِلَّهِ",
      "arti": "Segala puji bagi Allah"
    },
    {
      "judul": "Allahu Akbar",
      "arab": "اللَّهُ أَكْبَرُ",
      "arti": "Allah Maha Besar"
    },
    {
      "judul": "Laa Ilaha Illallah",
      "arab": "لَا إِلَهَ إِلَّا اللهُ",
      "arti": "Tiada Tuhan selain Allah"
    },
    {
      "judul": "Astaghfirullah",
      "arab": "أَسْتَغْفِرُ اللهَ",
      "arti": "Aku memohon ampun kepada Allah"
    },
  ];

  // ----------------------------
  // Smart Tasbih — Save Progress
  // ----------------------------
  Future<void> addDailyProgress() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final String today = DateTime.now().toIso8601String().substring(0, 10);

    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('tasbih')
        .doc(today);

    await ref.set({
      'total': FieldValue.increment(1),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ----------------------------
  // Increment logic
  // ----------------------------
  void increment() {
    setState(() {
      if (mode == 1) {
        count++;
      }

      else if (mode == 2) {
        if (dzikirList.isEmpty) return;
        if (dzikirIndex >= dzikirList.length) dzikirIndex = 0;

        count++;
        final int target = (dzikirList[dzikirIndex]["target"] as int?) ?? 0;

        if (count >= target) {
          if (dzikirIndex < dzikirList.length - 1) {
            dzikirIndex++;
            count = 0;
          } else {
            _showFinishDialog();
            dzikirIndex = 0;
            count = 0;
          }
        }
      }

      else if (mode == 3) {
        count++;
        addDailyProgress();
      }
    });
  }

  void resetCounter() {
    setState(() {
      count = 0;
      dzikirIndex = 0;
    });
  }

  // ----------------------------
  // Label counter
  // ----------------------------
  String currentLabel() {
    if (mode == 2) {
      return dzikirList[dzikirIndex]["label"] ?? "Dzikir";
    }
    return "Hitung Dzikir 🌸";
  }

  // ----------------------------
  // Finished dialog
  // ----------------------------
  void _showFinishDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Set Dzikir Selesai ✨", textAlign: TextAlign.center),
        content: Text("Anda telah menyelesaikan dzikir 33×3"),
        actions: [
          TextButton(
            child: Text("Ulang"),
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                count = 0;
                dzikirIndex = 0;
              });
            },
          ),
          TextButton(
            child: Text("Tutup"),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
    );
  }

  // ----------------------------
  // SHOW DZIKIR REFERENCE (mode 3)
  // ----------------------------
  void _showDzikirReference() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) => Container(
        padding: EdgeInsets.all(20),
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Text(
              "Bacaan Dzikir",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF6A2C3A),
              ),
            ),
            SizedBox(height: 16),

            Expanded(
              child: ListView.builder(
                itemCount: dzikirReference.length,
                itemBuilder: (_, i) {
                  final d = dzikirReference[i];
                  return Container(
                    margin: EdgeInsets.only(bottom: 12),
                    padding: EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d["judul"]!,
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFDB4C8A))),
                        SizedBox(height: 6),
                        Text(
                          d["arab"]!,
                          style: TextStyle(
                              fontSize: 20,
                              color: Color(0xFFDB4C8A),
                              height: 1.8),
                        ),
                        SizedBox(height: 6),
                        Text(
                          d["arti"]!,
                          style: GoogleFonts.poppins(
                              color: Colors.grey[700], fontSize: 13),
                        ),
                      ],
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  // ----------------------------
  // BUILD UI
  // ----------------------------
  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Tasbih Digital",
          style: GoogleFonts.poppins(
            color: Color(0xFF6A2C3A),
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (mode == 3)
            IconButton(
              icon: Icon(Icons.menu_book_rounded, color: Color(0xFFDB4C8A)),
              onPressed: _showDzikirReference,
            ),
        ],
      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFE6EF), Color(0xFFFFF9FB)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Mode selector
              Padding(
                padding: EdgeInsets.all(16),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 10)
                    ],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: mode,
                      items: [
                        DropdownMenuItem(value: 1, child: Text("Mode 1 — Tasbih Biasa")),
                        DropdownMenuItem(value: 2, child: Text("Mode 2 — Dzikir Set 33×3")),
                        DropdownMenuItem(value: 3, child: Text("Mode 3 — Smart Tasbih")),
                      ],
                      onChanged: (v) {
                        setState(() {
                          mode = v ?? 1;
                          count = 0;
                          dzikirIndex = 0;
                        });
                      },
                    ),
                  ),
                ),
              ),

              // Smart Tasbih Badge
              if (mode == 3 && user != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: StreamBuilder<DocumentSnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection("users")
                        .doc(user.uid)
                        .collection("tasbih")
                        .doc(DateTime.now().toIso8601String().substring(0, 10))
                        .snapshots(),
                    builder: (_, snap) {
                      final Map<String, dynamic>? ds =
                          snap.data?.data() as Map<String, dynamic>?;
                      final int total = (ds?["total"] as int?) ?? 0;

                      return Text(
                        "Hari ini kamu dzikir $total× ✨",
                        style: GoogleFonts.poppins(
                            color: Color(0xFF6A2C3A),
                            fontWeight: FontWeight.w600),
                      );
                    },
                  ),
                ),

              SizedBox(height: 20),

              // COUNTER UI
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        currentLabel(),
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6A2C3A),
                        ),
                      ),
                      SizedBox(height: 20),

                      // Circle Counter
                      Container(
                        width: 190,
                        height: 190,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xFFFFC6D9), Color(0xFFFFE6EF)],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.pink.withOpacity(0.25),
                              blurRadius: 18,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            "$count",
                            style: GoogleFonts.poppins(
                                fontSize: 60,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFDB4C8A)),
                          ),
                        ),
                      ),

                      SizedBox(height: 40),

                      ElevatedButton(
                        onPressed: increment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFDB4C8A),
                          shape: CircleBorder(),
                          padding: EdgeInsets.all(40),
                        ),
                        child: Icon(Icons.add, color: Colors.white, size: 36),
                      ),

                      SizedBox(height: 14),

                      TextButton.icon(
                        onPressed: resetCounter,
                        icon: Icon(Icons.refresh_rounded,
                            color: Color(0xFF6A2C3A)),
                        label: Text("Reset"),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
