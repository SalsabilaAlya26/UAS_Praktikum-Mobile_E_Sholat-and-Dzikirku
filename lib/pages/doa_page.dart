import 'dart:ui';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';

class DoaPage extends StatefulWidget {
  @override
  State<DoaPage> createState() => _DoaPageState();
}

class _DoaPageState extends State<DoaPage> {
  final AuthService _auth = AuthService();
  List<dynamic> rekomendasiDoa = [];
  bool loadingRekom = false;

  String searchQuery = ""; // SEARCH TEXT

  @override
  void initState() {
    super.initState();
    _loadRekomendasi();
  }

  // =========================== LOAD API ===========================
  Future<void> _loadRekomendasi() async {
    try {
      setState(() => loadingRekom = true);
      final res = await http.get(Uri.parse(
          "https://doa-doa-api-ahmadramadhan.fly.dev/api"));

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        if (body is List) {
          setState(() => rekomendasiDoa = body);
        }
      }
    } catch (e) {
      print("ERROR API: $e");
    } finally {
      setState(() => loadingRekom = false);
    }
  }

  // =========================== SAVE FIRESTORE ===========================
  Future<void> _saveDoa({
    required String nama,
    required String arab,
    required String latin,
    required String arti,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("doa")
        .add({
      "nama": nama,
      "arab": arab,
      "latin": latin,
      "arti": arti,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  // =========================== UPDATE FIRESTORE ===========================
  Future<void> _updateDoa(
    String docId, {
    required String nama,
    required String arab,
    required String latin,
    required String arti,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("doa")
        .doc(docId)
        .update({
      "nama": nama,
      "arab": arab,
      "latin": latin,
      "arti": arti,
    });
  }

  // =========================== DELETE FIRESTORE ===========================
  Future<void> _deleteDoa(String docId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("doa")
        .doc(docId)
        .delete();
  }

  // =========================== GLASS FORM MODAL ===========================
  Future<void> _showForm({
    required String title,
    required TextEditingController nama,
    required TextEditingController arab,
    required TextEditingController latin,
    required TextEditingController arti,
    required Future<void> Function() onSave,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
          child: Container(
            color: Colors.white.withOpacity(0.70),
            padding: EdgeInsets.fromLTRB(
              20,
              22,
              20,
              MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                      width: 60,
                      height: 6,
                      decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(20))),
                  SizedBox(height: 14),
                  Text(title,
                      style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF6A2C3A))),
                  SizedBox(height: 16),

                  _field(nama, "Nama Doa"),
                  SizedBox(height: 10),
                  _field(arab, "Arab", maxLines: 3),
                  SizedBox(height: 10),
                  _field(latin, "Latin", maxLines: 2),
                  SizedBox(height: 10),
                  _field(arti, "Arti / Terjemahan", maxLines: 3),

                  SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: Text("Batal"),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            await onSave();
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFFDB4C8A),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14))),
                          child: Text("Simpan"),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, {int maxLines = 1}) {
    return TextField(
      controller: c,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border:
            OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  // =========================== LIST REKOMENDASI ===========================
  void _showRekom() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            color: Colors.white.withOpacity(0.72),
            height: MediaQuery.of(context).size.height * 0.85,
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                    width: 60,
                    height: 6,
                    decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(20))),
                SizedBox(height: 12),
                Text("Rekomendasi Doa",
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700, fontSize: 18)),
                SizedBox(height: 12),
                Expanded(
                  child: loadingRekom
                      ? Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFFDB4C8A)))
                      : ListView.builder(
                          itemCount: rekomendasiDoa.length,
                          itemBuilder: (_, i) {
                            final d = rekomendasiDoa[i];

                            final nama =
                                d["doa"] ?? d["title"] ?? "Tanpa Judul";
                            final arti = d["artinya"] ?? d["arti"] ?? "-";
                            final arab = d["ayat"] ?? "";
                            final latin = d["latin"] ?? "";

                            return Card(
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                              child: ListTile(
                                title: Text(nama,
                                    style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600)),
                                subtitle: Text(arti,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                trailing: Icon(Icons.chevron_right,
                                    color: Color(0xFFDB4C8A)),
                                onTap: () {
                                  Navigator.pop(ctx);

                                  final n = TextEditingController(text: nama);
                                  final a = TextEditingController(text: arab);
                                  final l = TextEditingController(text: latin);
                                  final t = TextEditingController(text: arti);

                                  _showForm(
                                    title: "Tambah dari Rekomendasi",
                                    nama: n,
                                    arab: a,
                                    latin: l,
                                    arti: t,
                                    onSave: () => _saveDoa(
                                      nama: n.text.trim(),
                                      arab: a.text.trim(),
                                      latin: l.text.trim(),
                                      arti: t.text.trim(),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================== DETAIL DIALOG ===========================
  void _showDetail(Map data, String docId) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Text(data["nama"] ?? "",
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700, fontSize: 18)),
                SizedBox(height: 12),
                Text(data["arab"] ?? "",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 22,
                        color: Color(0xFFDB4C8A),
                        height: 1.8)),
                SizedBox(height: 10),
                Text(data["latin"] ?? "",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(color: Colors.grey[700])),
                SizedBox(height: 10),
                Text(data["arti"] ?? "",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(fontSize: 14)),
                SizedBox(height: 20),

                /// EDIT & DELETE
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    TextButton.icon(
                      icon: Icon(Icons.edit, color: Colors.blue),
                      label: Text("Edit"),
                      onPressed: () {
                        Navigator.pop(context);

                        final n = TextEditingController(text: data["nama"]);
                        final a = TextEditingController(text: data["arab"]);
                        final l = TextEditingController(text: data["latin"]);
                        final t = TextEditingController(text: data["arti"]);

                        _showForm(
                          title: "Edit Doa",
                          nama: n,
                          arab: a,
                          latin: l,
                          arti: t,
                          onSave: () => _updateDoa(
                            docId,
                            nama: n.text.trim(),
                            arab: a.text.trim(),
                            latin: l.text.trim(),
                            arti: t.text.trim(),
                          ),
                        );
                      },
                    ),
                    TextButton.icon(
                      icon: Icon(Icons.delete, color: Colors.red),
                      label: Text("Hapus"),
                      onPressed: () {
                        Navigator.pop(context);
                        _deleteDoa(docId);
                      },
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =========================== UI ===========================
  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text("Doa Harian 🌸",
            style: GoogleFonts.poppins(
                color: Color(0xFF6A2C3A), fontWeight: FontWeight.w600)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // pilih: manual / rekomendasi
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            builder: (ctx) => ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: Container(
                  padding: EdgeInsets.all(18),
                  color: Colors.white.withOpacity(0.75),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                          width: 60,
                          height: 6,
                          decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(20))),
                      SizedBox(height: 12),
                      ListTile(
                        leading: Icon(Icons.edit, color: Color(0xFFDB4C8A)),
                        title: Text("Tambah Manual"),
                        onTap: () {
                          Navigator.pop(ctx);
                          final n = TextEditingController();
                          final a = TextEditingController();
                          final l = TextEditingController();
                          final t = TextEditingController();

                          _showForm(
                            title: "Tambah Doa Manual",
                            nama: n,
                            arab: a,
                            latin: l,
                            arti: t,
                            onSave: () => _saveDoa(
                              nama: n.text.trim(),
                              arab: a.text.trim(),
                              latin: l.text.trim(),
                              arti: t.text.trim(),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading:
                            Icon(Icons.auto_awesome, color: Color(0xFFDB4C8A)),
                        title: Text("Tambah dari Rekomendasi"),
                        onTap: () {
                          Navigator.pop(ctx);
                          _showRekom();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        backgroundColor: Color(0xFFDB4C8A),
        icon: Icon(Icons.add),
        label: Text("Tambah Doa"),
      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFE6EF), Color(0xFFFFF9FB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: user == null
              ? Center(child: Text("Silakan login terlebih dahulu"))
              : Column(
                  children: [
                    // ================= SEARCH BAR =================
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: TextField(
                        onChanged: (v) {
                          setState(() => searchQuery = v.toLowerCase());
                        },
                        decoration: InputDecoration(
                          hintText: "Cari doa...",
                          prefixIcon: Icon(Icons.search),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),

                    // ================= LIST DOA =================
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection("users")
                            .doc(user.uid)
                            .collection("doa")
                            .orderBy("createdAt", descending: true)
                            .snapshots(),
                        builder: (_, snap) {
                          if (!snap.hasData)
                            return Center(
                                child: CircularProgressIndicator(
                                    color: Color(0xFFDB4C8A)));

                          final docs = snap.data!.docs;

                          // FILTER SEARCH
                          final filtered = docs.where((d) {
                            final nama =
                                (d["nama"] ?? "").toString().toLowerCase();
                            return nama.contains(searchQuery);
                          }).toList();

                          if (filtered.isEmpty) {
                            return Center(
                                child: Text("Tidak ada doa ditemukan 🌸",
                                    style: GoogleFonts.poppins()));
                          }

                          return ListView.builder(
                            padding: EdgeInsets.all(16),
                            itemCount: filtered.length,
                            itemBuilder: (_, i) {
                              final d = filtered[i];
                              final data = d.data() as Map<String, dynamic>;
                              return GestureDetector(
                                onTap: () => _showDetail(data, d.id),
                                child: Container(
                                  margin: EdgeInsets.only(bottom: 12),
                                  padding: EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: [
                                      BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 6,
                                          offset: Offset(0, 4))
                                    ],
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                          backgroundColor: Color(0xFFFFC6D9)
                                              .withOpacity(0.4),
                                          child: Icon(Icons.menu_book_rounded,
                                              color: Color(0xFFDB4C8A))),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: Text(data["nama"] ?? "-",
                                            style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w600)),
                                      ),
                                      Icon(Icons.chevron_right_rounded,
                                          color: Color(0xFFDB4C8A)),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
