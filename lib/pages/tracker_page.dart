import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../services/api_service.dart';

class TrackerPage extends StatefulWidget {
  @override
  State<TrackerPage> createState() => _TrackerPageState();
}

class _TrackerPageState extends State<TrackerPage> {
  final user = FirebaseAuth.instance.currentUser!;
  late DocumentReference todayDoc;

  Map<String, bool> tracker = {
    "Subuh": false,
    "Dzuhur": false,
    "Ashar": false,
    "Maghrib": false,
    "Isya": false,
  };

  Map<String, String> waktuSholat = {};
  String lokasi = "Mendeteksi lokasi...";
  DateTime today = DateTime.now();

  double? lat;
  double? lon;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final todayId = DateFormat('yyyy-MM-dd').format(today);

    todayDoc = FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("tracker")
        .doc(todayId);

    await _loadTracker();
    await _loadLocation();
    await _loadPrayerTime();
  }

  // =======================
  // FIRESTORE TRACKER
  // =======================
  Future<void> _loadTracker() async {
    final doc = await todayDoc.get();
    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      setState(() {
        tracker["Subuh"] = data["subuh"] ?? false;
        tracker["Dzuhur"] = data["dzuhur"] ?? false;
        tracker["Ashar"] = data["ashar"] ?? false;
        tracker["Maghrib"] = data["maghrib"] ?? false;
        tracker["Isya"] = data["isya"] ?? false;
      });
    }
  }

  Future<void> _saveTracker() async {
    await todayDoc.set({
      "subuh": tracker["Subuh"],
      "dzuhur": tracker["Dzuhur"],
      "ashar": tracker["Ashar"],
      "maghrib": tracker["Maghrib"],
      "isya": tracker["Isya"],
      "updatedAt": FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // =======================
  // LOCATION
  // =======================
  Future<void> _loadLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition();
      lat = pos.latitude;
      lon = pos.longitude;

      final place = await placemarkFromCoordinates(lat!, lon!);
      lokasi = place.first.locality ?? "Lokasi tidak diketahui";
    } catch (e) {
      lat = -7.9823;
      lon = 112.6300;
      lokasi = "Malang (default)";
    }
  }

  // =======================
  // PRAYER TIME API
  // =======================
  Future<void> _loadPrayerTime() async {
    final data = await ApiService.getPrayerTimes(
      lat: lat!,
      lon: lon!,
      date: today,
    );

    setState(() {
      waktuSholat = {
        "Subuh": data["Fajr"] ?? "-",
        "Dzuhur": data["Dhuhr"] ?? "-",
        "Ashar": data["Asr"] ?? "-",
        "Maghrib": data["Maghrib"] ?? "-",
        "Isya": data["Isha"] ?? "-",
      };
    });
  }

  // =======================
  // UI
  // =======================
  @override
  Widget build(BuildContext context) {
    final gradient =
        LinearGradient(colors: [Color(0xFFFFEAF3), Colors.white]);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Tracker Sholat",
          style: GoogleFonts.poppins(color: Color(0xFF6A2C3A)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(gradient: gradient),
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildList()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: Column(
        children: [
          Text(
            DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(today),
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6A2C3A),
            ),
          ),
          SizedBox(height: 4),
          Text(
            lokasi,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    return ListView(
      padding: EdgeInsets.symmetric(horizontal: 16),
      children: tracker.keys.map((sholat) {
        final checked = tracker[sholat]!;
        return GestureDetector(
          onTap: () {
            setState(() {
              tracker[sholat] = !checked;
            });
            _saveTracker();
          },
          child: Container(
            margin: EdgeInsets.only(bottom: 14),
            padding: EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: checked
                  ? Color(0xFFDB4C8A).withOpacity(0.2)
                  : Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4))
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      checked
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color:
                          checked ? Colors.green : Color(0xFF6A2C3A),
                      size: 28,
                    ),
                    SizedBox(width: 12),
                    Text(
                      sholat,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6A2C3A),
                      ),
                    ),
                  ],
                ),
                Text(
                  waktuSholat[sholat] ?? "-",
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    color: Color(0xFFDB4C8A),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}