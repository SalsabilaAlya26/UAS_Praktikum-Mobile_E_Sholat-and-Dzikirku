import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import 'package:intl/intl.dart';

class NotePage extends StatefulWidget {
  @override
  State<NotePage> createState() => _NotePageState();
}

class _NotePageState extends State<NotePage> {
  final AuthService _auth = AuthService();
  final TextEditingController _textCtrl = TextEditingController();

  // -----------------------------
  // POPUP ADD / EDIT CATATAN
  // -----------------------------
  void _showNoteDialog({String? docId, String? currentText}) {
    if (currentText != null) _textCtrl.text = currentText;
    else _textCtrl.clear();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          docId == null ? "Tambah Catatan" : "Edit Catatan",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: TextField(
          controller: _textCtrl,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: "Tulis catatanmu...",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Batal", style: GoogleFonts.poppins(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFFDB4C8A),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final isi = _textCtrl.text.trim();
              if (isi.isEmpty) return;

              final user = _auth.currentUser;
              if (user == null) return;

              final ref = FirebaseFirestore.instance
                  .collection("users")
                  .doc(user.uid)
                  .collection("notes");

              if (docId == null) {
                // NEW NOTE
                await ref.add({
                  "text": isi,
                  "createdAt": FieldValue.serverTimestamp(),
                });
              } else {
                // UPDATE NOTE
                await ref.doc(docId).update({"text": isi});
              }

              Navigator.pop(context);
            },
            child: Text("Simpan", style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  // -----------------------------
  // DELETE CATATAN
  // -----------------------------
  void _deleteNote(String id) {
    final user = _auth.currentUser;
    if (user == null) return;

    FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("notes")
        .doc(id)
        .delete();
  }

  // -----------------------------
  // FORMAT TANGGAL
  // -----------------------------
  String _formatTimestamp(Timestamp? ts) {
    if (ts == null) return "-";
    final dt = ts.toDate();
    return DateFormat("dd MMM yyyy • HH:mm").format(dt);
  }

  // -----------------------------
  // BUILD UI
  // -----------------------------
  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Catatan 🌸",
          style: GoogleFonts.poppins(
            color: Color(0xFF6A2C3A),
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xFFDB4C8A),
        child: Icon(Icons.add, color: Colors.white),
        onPressed: () => _showNoteDialog(),
      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFEEF3), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: user == null
            ? Center(child: Text("Silakan login untuk melihat catatan"))
            : StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("users")
                    .doc(user.uid)
                    .collection("notes")
                    .orderBy("createdAt", descending: true)
                    .snapshots(),
                builder: (_, snap) {
                  if (!snap.hasData) {
                    return Center(
                      child: CircularProgressIndicator(color: Color(0xFFDB4C8A)),
                    );
                  }

                  final docs = snap.data!.docs;

                  if (docs.isEmpty) {
                    return Center(
                      child: Text(
                        "Belum ada catatan.\nTambahkan yuk 🌸",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(color: Colors.grey),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.all(16),
                    itemCount: docs.length,
                    itemBuilder: (_, i) {
                      final doc = docs[i];
                      final data = doc.data() as Map<String, dynamic>;
                      final text = data["text"] ?? "";
                      final createdAt = _formatTimestamp(data["createdAt"]);

                      return Dismissible(
                        key: Key(doc.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: EdgeInsets.only(right: 28),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => _deleteNote(doc.id),

                        child: InkWell(
                          onTap: () => _showNoteDialog(
                            docId: doc.id,
                            currentText: text,
                          ),
                          child: Container(
                            margin: EdgeInsets.only(bottom: 14),
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                )
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  text,
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    color: Color(0xFF6A2C3A),
                                  ),
                                ),
                                SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Icon(Icons.access_time_rounded,
                                        size: 16, color: Colors.grey),
                                    SizedBox(width: 4),
                                    Text(
                                      createdAt,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}
