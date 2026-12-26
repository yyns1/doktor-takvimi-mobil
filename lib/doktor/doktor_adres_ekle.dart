import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';
import 'dart:convert'; // JSON işlemleri için
import 'package:flutter/services.dart'; // Dosya okumak için (rootBundle)

class DoktorAdresEkle extends StatefulWidget {
  @override
  _DoktorAdresEkleState createState() => _DoktorAdresEkleState();
}

class _DoktorAdresEkleState extends State<DoktorAdresEkle> {
  final _formKey = GlobalKey<FormState>();

  // SEÇENEK ANAHTARI: 0 = Klinik, 1 = Freelance
  int _secilenTip = 0;

  // Controller'lar
  final _baslikController = TextEditingController();
  final _adresController = TextEditingController();
  final _klinikAdiController = TextEditingController();
  final _klinikTelController = TextEditingController();

  // --- İL / İLÇE DEĞİŞKENLERİ ---
  List<dynamic> _illerListesi = []; // JSON'dan gelen tüm veri
  List<String> _ilcelerListesi = []; // Seçilen ilin ilçeleri (Sadece isimleri)
  String? _secilenSehir;
  String? _secilenIlce;
  bool _veriYukleniyor = true;

  double? _enlem;
  double? _boylam;
  bool _konumYukleniyor = false;
  bool _kaydediliyor = false;

  @override
  void initState() {
    super.initState();
    _ilIlceVerisiniYukle();
  }

  // --- JSON VERİSİNİ OKU ---
  Future<void> _ilIlceVerisiniYukle() async {
    try {
      // assets/json/il_ilce.json dosyasını senin yeni formatına göre kaydettiysen burası çalışır
      final String jsonString = await rootBundle.loadString(
        'assets/json/il_ilce.json',
      );
      final List<dynamic> jsonList = json.decode(jsonString);

      setState(() {
        _illerListesi = jsonList;
        _veriYukleniyor = false;
      });
    } catch (e) {
      setState(() {
        _veriYukleniyor = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("İl listesi yüklenemedi!")));
    }
  }

  // --- GPS KONUM ALMA ---
  Future<void> _konumAl() async {
    setState(() {
      _konumYukleniyor = true;
    });
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _enlem = position.latitude;
        _boylam = position.longitude;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Konum alındı! 📍"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Konum hatası: $e")));
    } finally {
      setState(() {
        _konumYukleniyor = false;
      });
    }
  }

  // --- KAYDETME İŞLEMİ ---
  Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate()) return;

    if (_secilenSehir == null || _secilenIlce == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Lütfen İl ve İlçe seçiniz."),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_enlem == null || _boylam == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Lütfen konum bilgisini alınız."),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _kaydediliyor = true;
    });

    try {
      final Map<String, dynamic> veri = {
        'KullaniciTipi': 'Doktor',
        'Baslik': _baslikController.text,
        'Sehir': _secilenSehir,
        'Ilce': _secilenIlce,
        'AcikAdres': _adresController.text,
        'Enlem': _enlem,
        'Boylam': _boylam,
      };

      if (_secilenTip == 0) {
        veri['KlinikAdi'] = _klinikAdiController.text;
        veri['KlinikTelefon'] = _klinikTelController.text;
      }

      await ApiService.post('/adres/ekle', veri);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Adres başarıyla kaydedildi! ✅"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Hata: $e"), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {
        _kaydediliyor = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Yeni Adres Ekle"),
        backgroundColor: Colors.teal,
      ),
      body: _veriYukleniyor
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // 1. TÜR SEÇİMİ
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          _buildSecenekButonu("🏥 Klinik / İş Yeri", 0),
                          _buildSecenekButonu("💼 Freelance / Ev", 1),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),

                    if (_secilenTip == 0) ...[
                      Text(
                        "Klinik Bilgileri",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.teal,
                        ),
                      ),
                      SizedBox(height: 10),
                      _buildTextField(
                        _klinikAdiController,
                        "Klinik Adı (Tabela)",
                        Icons.local_hospital,
                      ),
                      SizedBox(height: 10),
                      _buildTextField(
                        _klinikTelController,
                        "Klinik Telefonu",
                        Icons.phone,
                        isNumber: true,
                      ),
                      Divider(height: 30, thickness: 2),
                    ],

                    // 2. ADRES BİLGİLERİ (GÜNCELLENEN DROPDOWNLAR)
                    Text(
                      "Lokasyon Bilgileri",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                    SizedBox(height: 10),
                    _buildTextField(
                      _baslikController,
                      "Adres Başlığı (Örn: Merkez Şube)",
                      Icons.label,
                    ),
                    SizedBox(height: 15),

                    // --- İL SEÇİMİ (YENİ JSON'A GÖRE) ---
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: "İl Seçiniz",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(
                          Icons.location_city,
                          color: Colors.teal,
                        ),
                      ),
                      value: _secilenSehir,
                      items: _illerListesi.map<DropdownMenuItem<String>>((
                        item,
                      ) {
                        return DropdownMenuItem<String>(
                          value:
                              item['name'], // JSON'daki "name": "Adana" kısmı
                          child: Text(item['name']),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _secilenSehir = val;
                          _secilenIlce = null; // İl değişince ilçeyi sıfırla

                          // Seçilen ilin datasını bul
                          var secilenIlData = _illerListesi.firstWhere(
                            (element) => element['name'] == val,
                          );

                          // JSON yapısı değiştiği için ilçeleri çekerken map işlemi yapıyoruz
                          // Eskiden direkt String listesiydi, şimdi Obje listesi.
                          // "districts": [{"name": "Aladağ"}, ...] -> Sadece isimleri alıp listeye çeviriyoruz.
                          _ilcelerListesi = (secilenIlData['districts'] as List)
                              .map((e) => e['name'].toString())
                              .toList();
                        });
                      },
                      validator: (val) =>
                          val == null ? 'Lütfen il seçiniz' : null,
                    ),

                    SizedBox(height: 15),

                    // --- İLÇE SEÇİMİ (YENİ JSON'A GÖRE) ---
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: "İlçe Seçiniz",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.map, color: Colors.teal),
                        filled: _secilenSehir == null,
                        fillColor: Colors.grey[200],
                      ),
                      value: _secilenIlce,
                      items: _secilenSehir == null
                          ? []
                          : _ilcelerListesi.map<DropdownMenuItem<String>>((
                              ilceAdi,
                            ) {
                              return DropdownMenuItem<String>(
                                value: ilceAdi,
                                child: Text(ilceAdi),
                              );
                            }).toList(),
                      onChanged: _secilenSehir == null
                          ? null
                          : (val) {
                              setState(() {
                                _secilenIlce = val;
                              });
                            },
                      validator: (val) =>
                          val == null ? 'Lütfen ilçe seçiniz' : null,
                    ),

                    SizedBox(height: 15),
                    _buildTextField(
                      _adresController,
                      "Açık Adres / Tarif",
                      Icons.home,
                      maxLines: 3,
                    ),

                    SizedBox(height: 20),

                    // 4. GPS KONUM
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        border: Border.all(color: Colors.blue.shade200),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "GPS Konumu",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[800],
                                ),
                              ),
                              _konumYukleniyor
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : ElevatedButton.icon(
                                      onPressed: _konumAl,
                                      icon: Icon(Icons.my_location, size: 18),
                                      label: Text("Konumu Al"),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue,
                                      ),
                                    ),
                            ],
                          ),
                          if (_enlem != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                "✅ Alındı: $_enlem, $_boylam",
                                style: TextStyle(
                                  color: Colors.green[700],
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    SizedBox(height: 30),

                    // 5. KAYDET
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _kaydediliyor ? null : _kaydet,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                        ),
                        child: _kaydediliyor
                            ? CircularProgressIndicator(color: Colors.white)
                            : Text(
                                "ADRESİ KAYDET",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // YARDIMCI WIDGETLAR
  Widget _buildSecenekButonu(String text, int index) {
    bool isSelected = _secilenTip == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _secilenTip = index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.teal : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black54,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.phone : TextInputType.text,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.teal),
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      ),
      validator: (val) => val!.isEmpty ? 'Boş bırakılamaz' : null,
    );
  }
}
