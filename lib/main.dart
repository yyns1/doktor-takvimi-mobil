import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'auth/giris_secim_ekrani.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  await initializeDateFormatting('tr_TR', null);
  runApp(const AnaUygulama());
}

class AnaUygulama extends StatelessWidget {
  const AnaUygulama({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Doktor Takvimi',

      debugShowCheckedModeBanner: false,

      // Uygulamanın genel teması (renkler vb.)
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: GirisSecimEkrani(),
    );
  }
}
