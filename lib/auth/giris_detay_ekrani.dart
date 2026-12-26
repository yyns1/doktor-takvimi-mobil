import 'package:flutter/material.dart';

import '../hasta/hasta_ana_sayfasi.dart';
import '../doktor/doktor_ana_sayfasi.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class GirisDetayEkrani extends StatefulWidget {
  final String girisTipi;
  const GirisDetayEkrani({Key? key, required this.girisTipi}) : super(key: key);

  @override
  _GirisDetayEkraniState createState() => _GirisDetayEkraniState();
}

class _GirisDetayEkraniState extends State<GirisDetayEkrani> {
  late String sayfaBasligi;
  late String kullaniciAdiEtiketi;

  // --- KONTROLCÜLER (CONTROLLERS) ---

  final TextEditingController _kullaniciAdiController = TextEditingController();
  final TextEditingController _sifreController = TextEditingController();

  // Yükleniyor durumu için tek bir değişken
  bool _yukleniyor = false;

  @override
  void initState() {
    super.initState();
    // Gelen tipe göre etiketleri ayarla
    if (widget.girisTipi == "Doktor") {
      sayfaBasligi = "Veteriner Hekim Girişi";
      kullaniciAdiEtiketi = "E-posta";
    } else {
      sayfaBasligi = "Hayvan Sahibi Girişi";
      kullaniciAdiEtiketi = "E-posta";
    }
  }

  // API'ye bağlanacak tek fonksiyon
  // API'ye bağlanacak tek fonksiyon
  Future<void> _girisYap() async {
    setState(() {
      _yukleniyor = true;
    });

    try {
      // 1. GİRİŞ TİPİNE GÖRE ENDPOINT VE VERİYİ AYARLA
      String endpoint;
      Map<String, dynamic> veri = {
        'Email': _kullaniciAdiController.text.trim(),
        'Sifre': _sifreController.text.trim(),
      };

      if (widget.girisTipi == "Doktor") {
        endpoint = '/login/doktor';
      } else {
        endpoint = '/login/hasta';
      }

      // 2. API SERVİSİNİ KULLAN
      final responseData = await ApiService.post(endpoint, veri);

      // 3. TOKEN'I KAYDET
      final token = responseData['token'] as String?;
      if (token != null) {
        await AuthService.saveToken(token, widget.girisTipi.toLowerCase());
      }

      // 4. BAŞARILI: Hangi sayfaya yönlendireceğimizi kontrol et
      if (widget.girisTipi == "Doktor") {
        // --- DOKTOR BAŞARILI GİRİŞ ---
        final Map<String, dynamic> doktorData = responseData['doktor'];
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => DoktorAnaSayfasi(doktorBilgileri: doktorData),
          ),
        );
      } else {
        // --- HASTA YÖNLENDİRMESİ ---
        final Map<String, dynamic> hastaData =
            (responseData['hasta'] as Map<String, dynamic>?) ??
            {'Ad': 'Misafir', 'Id': 0};

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HastaAnaSayfa(hastaBilgileri: hastaData),
          ),
        );
      }
    } catch (e) {
      // Hata durumu - ApiService zaten hata mesajını hazırlıyor
      _mesajGoster(context, 'Hata: $e', Colors.red);
    }

    setState(() {
      _yukleniyor = false;
    });
  }

  // Mesaj gösterme fonksiyonu
  void _mesajGoster(BuildContext context, String mesaj, Color renk) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mesaj), backgroundColor: renk));
  }

  // --- ARAYÜZ (BUILD METODU) ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(sayfaBasligi)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _kullaniciAdiController,
              decoration: InputDecoration(
                labelText: kullaniciAdiEtiketi,
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 16),

            TextField(
              controller: _sifreController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Şifre",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 24),

            _yukleniyor
                ? CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _girisYap,
                    child: Text("Giriş Yap"),
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 50),
                      textStyle: TextStyle(fontSize: 18),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
