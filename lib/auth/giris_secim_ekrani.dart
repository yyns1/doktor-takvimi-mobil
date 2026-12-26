import 'package:flutter/material.dart';
import 'giris_detay_ekrani.dart';
import 'genel_kayit_sayfasi.dart'; // <--- YENİ DOSYAYI BURAYA EKLEDİK

class GirisSecimEkrani extends StatelessWidget {
  const GirisSecimEkrani({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Veteriner Kapımda'), centerTitle: true),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            // DOKTOR GİRİŞİ
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GirisDetayEkrani(girisTipi: "Doktor"),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                backgroundColor: Colors.green, // Doktorlara yeşil yakışır
                textStyle: TextStyle(fontSize: 16),
              ),
              child: Text(
                'Veteriner Hekim Girişi',
                style: TextStyle(color: Colors.white),
              ),
            ),
            SizedBox(height: 20),

            // HASTA GİRİŞİ
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GirisDetayEkrani(girisTipi: "Hasta"),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                textStyle: TextStyle(fontSize: 16),
              ),
              child: Text('Hayvan Sahibi Girişi'),
            ),
            SizedBox(height: 40),

            Text("Hesabın yok mu?"),

            // --- İŞTE DEĞİŞTİRDİĞİMİZ KISIM ---
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => GenelKayitSayfasi()),
                );
              },
              child: Text(
                'Hemen Kayıt Ol',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
