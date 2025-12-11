import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'package:intl/date_symbol_data_local.dart'; // ✅ WAJIB
import 'theme.dart';
import 'pages/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ INIT LOCAL DATE (PENTING BANGET)
  await initializeDateFormatting('id_ID', null);

  // ✅ INIT FIREBASE
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(UtsMobileApp());
}

class UtsMobileApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'uts_mobile',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      locale: const Locale('id', 'ID'), // ✅ SET LOCALE
      home: SplashPage(),
    );
  }
}