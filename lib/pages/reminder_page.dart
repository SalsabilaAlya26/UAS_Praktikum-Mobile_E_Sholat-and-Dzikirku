import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../services/api_service.dart';

class ReminderPage extends StatefulWidget {
  @override
  State<ReminderPage> createState() => _ReminderPageState();
}

class _ReminderPageState extends State<ReminderPage> {
  Map<String, dynamic>? jadwal;
  bool loading = true;
  bool error = false;

  String locationName = "Mendeteksi lokasi...";
  DateTime selectedDate = DateTime.now();

  double? lat;
  double? lon;

  @override
  void initState() {
    super.initState();
    _prepareLocationAndLoad();
  }

  // =========================
  // 1. IZIN LOKASI + GET GPS
  // =========================
  Future<void> _prepareLocationAndLoad() async {
    await _checkPermission();
    await _getLocation();
    await _loadJadwal();
  }

  Future<void> _checkPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
  }

  Future<void> _getLocation() async {
    try {
      final Position pos = await Geolocator.getCurrentPosition();
      lat = pos.latitude;
      lon = pos.longitude;

      List<Placemark> placemarks = await placemarkFromCoordinates(lat!, lon!);
      locationName = placemarks.first.locality ?? "Lokasi tidak diketahui";
    } catch (e) {
      locationName = "Lokasi gagal didapat";
      lat = -7.9823; // fallback Malang
      lon = 112.6300;
    }
  }

  // =========================
  // 2. LOAD API SHOLAT
  // =========================
  Future<void> _loadJadwal() async {
    setState(() {
      loading = true;
      error = false;
    });

    try {
      final data = await ApiService.getPrayerTimes(
        lat: lat!,
        lon: lon!,
        date: selectedDate,
      );

      setState(() {
        jadwal = data;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = true;
        loading = false;
      });
    }
  }

  // =========================
  // 3. DATE PICKER
  // =========================
  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      selectedDate = picked;
      _loadJadwal();
    }
  }

  // =========================
  // 4. BUILD UI
  // =========================
  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(
      colors: [Color(0xFFFFE6EF), Color(0xFFFFF9FB)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text("Jadwal Sholat",
            style: GoogleFonts.poppins(color: Color(0xFF6A2C3A))),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.calendar_month, color: Color(0xFFDB4C8A)),
            onPressed: pickDate,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: gradient),
        child: loading
            ? _buildLoading()
            : error
                ? _buildError()
                : _buildContent(),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Color(0xFFDB4C8A)),
          SizedBox(height: 14),
          Text("Memuat jadwal...",
              style: GoogleFonts.poppins(color: Colors.grey[700])),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Text(
        "Gagal memuat jadwal 😢",
        style: GoogleFonts.poppins(color: Colors.redAccent, fontSize: 16),
      ),
    );
  }

  Widget _buildContent() {
    final waktu = {
      "Fajr": "Subuh",
      "Dhuhr": "Dzuhur",
      "Asr": "Ashar",
      "Maghrib": "Maghrib",
      "Isha": "Isya",
    };

    return RefreshIndicator(
      onRefresh: _loadJadwal,
      color: Color(0xFFDB4C8A),
      child: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Center(
            child: Text(
              "$locationName",
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Color(0xFF6A2C3A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Center(
            child: Text(
              "${selectedDate.day}-${selectedDate.month}-${selectedDate.year}",
              style: GoogleFonts.poppins(
                  fontSize: 13, color: Colors.grey[700]),
            ),
          ),
          SizedBox(height: 20),

          ...waktu.entries.map((e) {
            return Container(
              margin: EdgeInsets.only(bottom: 14),
              padding: EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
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
                  Text(e.value,
                      style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Color(0xFF6A2C3A),
                          fontWeight: FontWeight.w600)),
                  Text(
                    jadwal![e.key] ?? "-",
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Color(0xFFDB4C8A),
                        fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            );
          })
        ],
      ),
    );
  }
}
