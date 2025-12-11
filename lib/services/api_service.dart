import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static Future<Map<String, dynamic>> getPrayerTimes({
    required double lat,
    required double lon,
    required DateTime date,
  }) async {
    final url = Uri.parse(
      "https://api.aladhan.com/v1/timings/${date.millisecondsSinceEpoch ~/ 1000}"
      "?latitude=$lat&longitude=$lon&method=2",
    );

    final res = await http.get(url);
    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      return body["data"]["timings"];
    } else {
      throw Exception("Gagal memuat jadwal (${res.statusCode})");
    }
  }
}
