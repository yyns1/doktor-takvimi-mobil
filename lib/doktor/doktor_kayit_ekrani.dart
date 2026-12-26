import 'package:flutter/material.dart';
import '../services/api_service.dart';

class DoktorKayitEkrani extends StatefulWidget {
  @override
  _DoktorKayitEkraniState createState() => _DoktorKayitEkraniState();
}

class _DoktorKayitEkraniState extends State<DoktorKayitEkrani> {
  final _formKey = GlobalKey<FormState>();

  // Controller'lar
  final TextEditingController _adSoyadController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _telefonController = TextEditingController();
  final TextEditingController _sifreController = TextEditingController();
  final TextEditingController _sehirController = TextEditingController();
  final TextEditingController _adresController = TextEditingController();

  // Veterinerlik Alanları (Dropdown için)
  String _secilenUzmanlik = 'Evcil Hayvan (Kedi/Köpek)';
  final List<String> _uzmanliklar = [
    'Evcil Hayvan (Kedi/Köpek)',
    'Büyükbaş (Sığır/Manda)',
    'Küçükbaş (Koyun/Keçi)',
    'At Hekimliği',
    'Kanatlı (Tavuk/Hindi)',
    'Egzotik Hayvanlar',
    'Genel Cerrahi',
  ];

  bool _yukleniyor = false;

  Future<void> _kayitOl() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _yukleniyor = true;
    });

    try {
      final responseData = await ApiService.post('/register/doktor', {
        'AdSoyad': _adSoyadController.text,
        'Email': _emailController.text.trim(),
        'Telefon': _telefonController.text.trim(),
        'Sifre': _sifreController.text,
        'UzmanlikAlani': _secilenUzmanlik,
        'Sehir': _sehirController.text.trim(),
        'Adres': _adresController.text,
      });

      // Başarılı!
      _mesajGoster(
        'Kayıt Başarılı!',
        'Hesabınız oluşturuldu. Yöneticiler tarafından belgeleriniz doğrulandıktan sonra giriş yapabileceksiniz.',
        true,
      );
    } catch (e) {
      _mesajGoster('Bağlantı Hatası', 'Sunucuya ulaşılamadı: $e', false);
    } finally {
      if (mounted)
        setState(() {
          _yukleniyor = false;
        });
    }
  }

  void _mesajGoster(String baslik, String icerik, bool basariliMi) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(baslik),
        content: Text(icerik),
        actions: [
          TextButton(
            child: Text("Tamam"),
            onPressed: () {
              Navigator.of(ctx).pop();
              if (basariliMi) {
                Navigator.of(context).pop(); // Kayıt ekranını kapat, girişe dön
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Veteriner Hekim Kaydı")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                Icon(
                  Icons.pets,
                  size: 80,
                  color: Colors.green,
                ), // Veteriner İkonu
                SizedBox(height: 20),

                // Ad Soyad
                TextFormField(
                  controller: _adSoyadController,
                  decoration: InputDecoration(
                    labelText: "Ad Soyad / Klinik Adı",
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => val!.isEmpty ? "Zorunlu alan" : null,
                ),
                SizedBox(height: 10),

                // Uzmanlık Seçimi (Dropdown)
                DropdownButtonFormField<String>(
                  value: _secilenUzmanlik,
                  decoration: InputDecoration(
                    labelText: "Hizmet Alanınız",
                    border: OutlineInputBorder(),
                  ),
                  items: _uzmanliklar.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _secilenUzmanlik = newValue!;
                    });
                  },
                ),
                SizedBox(height: 10),

                // Şehir
                TextFormField(
                  controller: _sehirController,
                  decoration: InputDecoration(
                    labelText: "Hizmet Verdiğiniz Şehir",
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => val!.isEmpty ? "Zorunlu alan" : null,
                ),
                SizedBox(height: 10),

                // Adres (Detaylı)
                TextFormField(
                  controller: _adresController,
                  decoration: InputDecoration(
                    labelText: "Klinik veya Merkez Adresi",
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                SizedBox(height: 10),

                // Telefon
                TextFormField(
                  controller: _telefonController,
                  decoration: InputDecoration(
                    labelText: "Telefon",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (val) => val!.isEmpty ? "Zorunlu alan" : null,
                ),
                SizedBox(height: 10),

                // E-posta (Giriş İçin Önemli)
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: "E-posta Adresi",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) =>
                      val!.contains('@') ? null : "Geçerli bir e-posta girin",
                ),
                SizedBox(height: 10),

                // Şifre
                TextFormField(
                  controller: _sifreController,
                  decoration: InputDecoration(
                    labelText: "Şifre",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock),
                  ),
                  obscureText: true,
                  validator: (val) =>
                      val!.length < 6 ? "En az 6 karakter olmalı" : null,
                ),
                SizedBox(height: 20),

                // Kayıt Butonu
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _yukleniyor ? null : _kayitOl,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                    ),
                    child: _yukleniyor
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text(
                            "HEKİM OLARAK KAYIT OL",
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
