import 'package:flutter/material.dart';
import '../services/api_service.dart';

class HastaKayitEkrani extends StatefulWidget {
  const HastaKayitEkrani({Key? key}) : super(key: key);

  @override
  _HastaKayitEkraniState createState() => _HastaKayitEkraniState();
}

class _HastaKayitEkraniState extends State<HastaKayitEkrani> {
  // Her bir TextField için ayrı bir 'controller'
  final _adController = TextEditingController();
  final _soyadController = TextEditingController();
  final _tcController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefonController = TextEditingController();
  final _sifreController = TextEditingController();

  bool _yukleniyor = false;

  // Kayıt işlemini yapacak fonksiyon
  Future<void> _kayitOl() async {
    // Tüm controller'lardaki verileri al ve boşlukları temizle
    final Map<String, String> veri = {
      "ad": _adController.text.trim(),
      "soyad": _soyadController.text.trim(),
      "tc": _tcController.text.trim(),
      "email": _emailController.text.trim(),
      "sifre": _sifreController.text.trim(),
      "telefon": _telefonController.text.trim(),
    };

    // Zorunlu alan kontrolü
    if (veri["ad"]!.isEmpty ||
        veri["soyad"]!.isEmpty ||
        veri["tc"]!.isEmpty ||
        veri["email"]!.isEmpty ||
        veri["sifre"]!.isEmpty) {
      _mesajGoster(
        context,
        'Lütfen tüm zorunlu alanları doldurun.',
        Colors.red,
      );
      return;
    }

    setState(() {
      _yukleniyor = true;
    });

    try {
      final responseData = await ApiService.post('/register/hasta', veri);
      _mesajGoster(context, responseData['mesaj'], Colors.green);
      // Kayıt başarılıysa, 3 saniye bekle ve giriş ekranına geri dön
      await Future.delayed(Duration(seconds: 3));
      Navigator.of(context).pop(); // Kayıt ekranını kapat
    } catch (e) {
      _mesajGoster(context, 'Hata: $e', Colors.red);
    }

    setState(() {
      _yukleniyor = false;
    });
  }

  // Mesaj gösterme fonksiyonu (SnackBar)
  void _mesajGoster(BuildContext context, String mesaj, Color renk) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mesaj), backgroundColor: renk));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Yeni Hasta Kaydı')),
      // ListView, ekran dolup taştığında kaydırma (scroll) özelliği sağlar
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildTextField(_adController, 'Ad'),
          SizedBox(height: 12),
          _buildTextField(_soyadController, 'Soyad'),
          SizedBox(height: 12),
          _buildTextField(
            _tcController,
            'T.C. Kimlik No',
            klavyeTipi: TextInputType.number,
          ),
          SizedBox(height: 12),
          _buildTextField(
            _emailController,
            'E-posta Adresi',
            klavyeTipi: TextInputType.emailAddress,
          ),
          SizedBox(height: 12),
          _buildTextField(
            _telefonController,
            'Telefon (Opsiyonel)',
            klavyeTipi: TextInputType.phone,
          ),
          SizedBox(height: 12),
          _buildTextField(_sifreController, 'Şifre', gizliMi: true),
          SizedBox(height: 24),

          _yukleniyor
              ? Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _kayitOl,
                  child: Text('Kayıt Ol'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 50),
                    textStyle: TextStyle(fontSize: 18),
                  ),
                ),
        ],
      ),
    );
  }

  // Tekrar eden TextField'ları oluşturmak için yardımcı bir fonksiyon
  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    bool gizliMi = false,
    TextInputType klavyeTipi = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: gizliMi,
      keyboardType: klavyeTipi,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
    );
  }
}
