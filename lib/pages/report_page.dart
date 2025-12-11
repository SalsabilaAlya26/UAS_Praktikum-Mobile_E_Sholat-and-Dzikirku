import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class ReportPage extends StatefulWidget {
  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage>
    with SingleTickerProviderStateMixin {

  final user = FirebaseAuth.instance.currentUser!;
  late TabController tabController;

  int selectedRange = 7;
  DateTime now = DateTime.now();

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
  }

  DateTime get startDate =>
      now.subtract(Duration(days: selectedRange - 1));

  // =============================
  // SHOLAT DATA
  // =============================
  Future<Map<String, int>> fetchSholatStats() async {
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('tracker')
        .get();

    Map<String, int> result = {
      "Subuh": 0,
      "Dzuhur": 0,
      "Ashar": 0,
      "Maghrib": 0,
      "Isya": 0,
    };

    for (var doc in snap.docs) {
      final date = DateTime.tryParse(doc.id);
      if (date != null && date.isAfter(startDate.subtract(Duration(days: 1)))) {
        final data = doc.data();
        if (data["subuh"] == true) result["Subuh"] = result["Subuh"]! + 1;
        if (data["dzuhur"] == true) result["Dzuhur"] = result["Dzuhur"]! + 1;
        if (data["ashar"] == true) result["Ashar"] = result["Ashar"]! + 1;
        if (data["maghrib"] == true) result["Maghrib"] = result["Maghrib"]! + 1;
        if (data["isya"] == true) result["Isya"] = result["Isya"]! + 1;
      }
    }
    return result;
  }

  // =============================
  // DZIKIR DATA
  // =============================
  Future<Map<String, int>> fetchDzikirStats() async {
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('tasbih')
        .get();

    Map<String, int> result = {};

    for (var doc in snap.docs) {
      final date = DateTime.tryParse(doc.id);
      if (date != null && date.isAfter(startDate.subtract(Duration(days: 1)))) {
        result[DateFormat('dd/MM').format(date)] =
            (doc.data()['total'] ?? 0) as int;
      }
    }
    return result;
  }

  // =============================
  // BAR CHART SHOLAT
  // =============================
  Widget buildSholatChart(Map<String, int> data) {
    return BarChart(
      BarChartData(
        maxY: selectedRange.toDouble(),
        barGroups: data.entries.toList().asMap().entries.map((e) {
          return BarChartGroupData(
            x: e.key,
            barRods: [
              BarChartRodData(
                toY: e.value.value.toDouble(),
                color: Color(0xFFDB4C8A),
                width: 18,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          );
        }).toList(),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                return Text(
                  data.keys.elementAt(value.toInt()),
                  style: TextStyle(fontSize: 11),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(show: false),
        borderData: FlBorderData(show: false),
      ),
    );
  }

  // =============================
  // BAR CHART DZIKIR
  // =============================
  Widget buildDzikirChart(Map<String, int> data) {
    return BarChart(
      BarChartData(
        barGroups: data.entries.toList().asMap().entries.map((e) {
          return BarChartGroupData(
            x: e.key,
            barRods: [
              BarChartRodData(
                toY: e.value.value.toDouble(),
                color: Colors.green,
                width: 18,
              ),
            ],
          );
        }).toList(),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                return Text(
                  data.keys.elementAt(value.toInt()),
                  style: TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          leftTitles:
              AxisTitles(sideTitles: SideTitles(showTitles: true)),
        ),
        gridData: FlGridData(show: false),
        borderData: FlBorderData(show: false),
      ),
    );
  }

  // =============================
  // FILTER
  // =============================
  Widget buildFilter() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [1, 7, 14].map((day) {
          return ChoiceChip(
            label: Text(day == 1 ? "Hari Ini" : "$day Hari"),
            selected: selectedRange == day,
            selectedColor: Color(0xFFDB4C8A),
            labelStyle: TextStyle(
                color: selectedRange == day ? Colors.white : Colors.black),
            onSelected: (_) => setState(() => selectedRange = day),
          );
        }).toList(),
      ),
    );
  }

  // =============================
  // UI
  // =============================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Laporan Aktivitas",
            style: GoogleFonts.poppins(color: Color(0xFF6A2C3A))),
        bottom: TabBar(
          controller: tabController,
          labelColor: Color(0xFFDB4C8A),
          tabs: [
            Tab(text: "Sholat"),
            Tab(text: "Dzikir"),
          ],
        ),
      ),
      body: Column(
        children: [
          buildFilter(),
          Expanded(
            child: TabBarView(
              controller: tabController,
              children: [
                buildSholatTab(),
                buildDzikirTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =============================
  // TAB SHOLAT
  // =============================
  Widget buildSholatTab() {
    return FutureBuilder<Map<String, int>>(
      future: fetchSholatStats(),
      builder: (context, snap) {
        if (!snap.hasData) return Center(child: CircularProgressIndicator());
        final data = snap.data!;
        final total = data.values.fold(0, (a, b) => a + b);

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                "Total Sholat Tercatat: $total",
                style: GoogleFonts.poppins(
                    fontSize: 16, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 10),
              Expanded(child: buildSholatChart(data)),
              SizedBox(height: 10),
              ...data.entries.map((e) => ListTile(
                    title: Text(e.key),
                    trailing: Text("${e.value} kali"),
                  )),
            ],
          ),
        );
      },
    );
  }

  // =============================
  // TAB DZIKIR
  // =============================
  Widget buildDzikirTab() {
    return FutureBuilder<Map<String, int>>(
      future: fetchDzikirStats(),
      builder: (context, snap) {
        if (!snap.hasData) return Center(child: CircularProgressIndicator());
        final data = snap.data!;
        final total = data.values.fold(0, (a, b) => a + b);

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text("Total Dzikir",
                  style: GoogleFonts.poppins(fontSize: 18)),
              Text(
                "$total",
                style: GoogleFonts.poppins(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFDB4C8A)),
              ),
              SizedBox(height: 20),
              Expanded(child: buildDzikirChart(data)),
            ],
          ),
        );
      },
    );
  }
}