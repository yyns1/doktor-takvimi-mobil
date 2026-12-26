import 'package:flutter/material.dart';
import '../services/api_service.dart';

class GenelKayitSayfasi extends StatefulWidget {
  @override
  _GenelKayitSayfasiState createState() => _GenelKayitSayfasiState();
}

class _GenelKayitSayfasiState extends State<GenelKayitSayfasi> {
  // false: Hayvan Sahibi, true: Veteriner Hekim
  bool _hekimSecili = false;

  final _formKey = GlobalKey<FormState>();
  bool _yukleniyor = false;

  // --- ORTAK CONTROLLERLAR ---
  final TextEditingController _adController = TextEditingController();
  final TextEditingController _soyadController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _telefonController = TextEditingController();
  final TextEditingController _sifreController = TextEditingController();

  // --- SADECE HEKİM İÇİN ---
  final TextEditingController _sehirController = TextEditingController();
  final TextEditingController _adresController = TextEditingController();

  String _secilenUzmanlik = 'Evcil Hayvan (Kedi/Köpek)';
  final List<String> _uzmanliklar = [
    'Evcil Hayvan (Kedi/Köpek)',
    'Büyükbaş (Sığır/Manda)',
    'Küçükbaş (Koyun/Keçi)',
    'At Hekimliği',
    'Kanatlı (Tavuk/Hindi)',
    'Egzotik Hayvanlar',
  ];

  Future<void> _kayitOl() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _yukleniyor = true;
    });

    try {
      // API ADRESİ BELİRLEME
      final String endpoint = _hekimSecili
          ? '/register/doktor'
          : '/register/hasta';

      Map<String, dynamic> veri = {
        'Ad': _adController.text.trim(),
        'Soyad': _soyadController.text.trim(),
        'Email': _emailController.text.trim(),
        'Telefon': _telefonController.text.trim(),
        'Sifre': _sifreController.text,
      };

      if (_hekimSecili) {
        veri.addAll({
          'UzmanlikAlani': _secilenUzmanlik,
          'Sehir': _sehirController.text.trim(),
          'Adres': _adresController.text,
        });
      }

      final responseData = await ApiService.post(endpoint, veri);

      String mesaj = _hekimSecili
          ? 'Başvurunuz alındı! Belgeleriniz doğrulandıktan sonra giriş yapabileceksiniz.'
          : 'Kayıt başarılı! Hemen giriş yapabilirsiniz.';
      _mesajGoster('Tebrikler', mesaj, true);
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
                Navigator.of(context).pop(); // Sayfayı kapat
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
      appBar: AppBar(
        title: Text(_hekimSecili ? "Hekim Başvurusu" : "Hayvan Sahibi Kaydı"),
        backgroundColor: _hekimSecili ? Colors.green[700] : Colors.blue[700],
      ),
      body: Column(
        children: [
          // --- SEÇİM ALANI ---
          Container(
            color: Colors.grey[200],
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _hekimSecili = false),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: !_hekimSecili
                            ? Colors.blue[700]
                            : Colors.grey[200],
                        border: !_hekimSecili
                            ? Border(
                                bottom: BorderSide(
                                  color: Colors.blue,
                                  width: 4,
                                ),
                              )
                            : null,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.pets,
                            color: !_hekimSecili ? Colors.white : Colors.grey,
                          ),
                          Text(
                            "HAYVAN SAHİBİ",
                            style: TextStyle(
                              color: !_hekimSecili ? Colors.white : Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _hekimSecili = true),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: _hekimSecili
                            ? Colors.green[700]
                            : Colors.grey[200],
                        border: _hekimSecili
                            ? Border(
                                bottom: BorderSide(
                                  color: Colors.green,
                                  width: 4,
                                ),
                              )
                            : null,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.medical_services,
                            color: _hekimSecili ? Colors.white : Colors.grey,
                          ),
                          Text(
                            "VETERİNER HEKİM",
                            style: TextStyle(
                              color: _hekimSecili ? Colors.white : Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // --- FORM ALANI ---
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Text(
                      _hekimSecili
                          ? "Hekim ağımıza katılmak için formu doldurun."
                          : "Veteriner hekimlere ulaşmak için hesap oluşturun.",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    SizedBox(height: 20),

                    TextFormField(
                      controller: _adController,
                      decoration: InputDecoration(
                        labelText: "Ad",
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val!.isEmpty ? "Ad gerekli" : null,
                    ),
                    SizedBox(height: 10),

                    TextFormField(
                      controller: _soyadController,
                      decoration: InputDecoration(
                        labelText: "Soyad",
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val!.isEmpty ? "Soyad gerekli" : null,
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _telefonController,
                      decoration: InputDecoration(
                        labelText: "Telefon",
                        prefixIcon: Icon(Icons.phone),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val!.isEmpty ? "Gerekli" : null,
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: "E-posta",
                        prefixIcon: Icon(Icons.email),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) =>
                          val!.contains('@') ? null : "Geçersiz E-posta",
                    ),
                    SizedBox(height: 10),
                    TextFormField(
                      controller: _sifreController,
                      decoration: InputDecoration(
                        labelText: "Şifre",
                        prefixIcon: Icon(Icons.lock),
                        border: OutlineInputBorder(),
                      ),
                      obscureText: true,
                      validator: (val) =>
                          val!.length < 6 ? "En az 6 karakter" : null,
                    ),
                    SizedBox(height: 10),

                    if (_hekimSecili) ...[
                      DropdownButtonFormField(
                        value: _secilenUzmanlik,
                        items: _uzmanliklar
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _secilenUzmanlik = v as String),
                        decoration: InputDecoration(
                          labelText: "Uzmanlık",
                          border: OutlineInputBorder(),
                        ),
                      ),
                      SizedBox(height: 10),
                      TextFormField(
                        controller: _sehirController,
                        decoration: InputDecoration(
                          labelText: "Şehir",
                          prefixIcon: Icon(Icons.location_city),
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) => val!.isEmpty ? "Gerekli" : null,
                      ),
                      SizedBox(height: 10),
                      TextFormField(
                        controller: _adresController,
                        decoration: InputDecoration(
                          labelText: "Klinik Adresi",
                          prefixIcon: Icon(Icons.map),
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],

                    SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _kayitOl,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _hekimSecili
                              ? Colors.green[700]
                              : Colors.blue[700],
                        ),
                        child: Text(
                          _hekimSecili ? "HEKİM BAŞVURUSU" : "KAYIT OL",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
