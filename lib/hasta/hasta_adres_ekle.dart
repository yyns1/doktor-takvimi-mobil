// lib/hasta/hasta_adres_ekle.dart

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class HastaAdresEkle extends StatefulWidget {
  @override
  _HastaAdresEkleState createState() => _HastaAdresEkleState();
}

class _HastaAdresEkleState extends State<HastaAdresEkle> {
  final _formKey = GlobalKey<FormState>();

  // Controller'lar
  final _baslikController = TextEditingController();
  final _adresController = TextEditingController();

  // İl/İlçe
  List<dynamic> _illerListesi = [];
  List<String> _ilcelerListesi = [];
  String? _secilenSehir;
  String? _secilenIlce;
  bool _veriYukleniyor = true;

  // Konum
  double? _enlem;
  double? _boylam;
  bool _konumYukleniyor = false;
  bool _kaydediliyor = false;

  @override
  void initState() {
    super.initState();
    _ilIlceVerisiniYukle();
  }

  // JSON Yükle (Doktor tarafındakiyle aynı mantık)
  Future<void> _ilIlceVerisiniYukle() async {
    try {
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
    }
  }

  // GPS Konum Al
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

  // KAYDET (ÖNEMLİ KISIM BURASI)
  Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate()) return;

    if (_secilenSehir == null || _secilenIlce == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Lütfen İl ve İlçe seçiniz.")));
      return;
    }
    if (_enlem == null || _boylam == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Lütfen konum alınız.")));
      return;
    }

    setState(() {
      _kaydediliyor = true;
    });

    try {
      final Map<String, dynamic> veri = {
        'KullaniciTipi': 'Hasta', // 👈 İŞTE SİHİRLİ KELİME
        'Baslik': _baslikController.text,
        'Sehir': _secilenSehir,
        'Ilce': _secilenIlce,
        'AcikAdres': _adresController.text,
        'Enlem': _enlem,
        'Boylam': _boylam,
      };

      await ApiService.post('/adres/ekle', veri);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Adres kaydedildi! ✅"),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true); // Listeyi yenilemek için true dön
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
        backgroundColor: Colors.orange,
      ), // Hasta rengi turuncu olsun
      body: _veriYukleniyor
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _baslikController,
                      decoration: InputDecoration(
                        labelText: "Adres Başlığı (Örn: Evim)",
                        prefixIcon: Icon(Icons.label, color: Colors.orange),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) =>
                          val!.isEmpty ? 'Boş bırakılamaz' : null,
                    ),
                    SizedBox(height: 15),

                    // İL SEÇİMİ
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: "İl Seçiniz",
                        border: OutlineInputBorder(),
                      ),
                      value: _secilenSehir,
                      items: _illerListesi.map<DropdownMenuItem<String>>((
                        item,
                      ) {
                        return DropdownMenuItem<String>(
                          value: item['name'],
                          child: Text(item['name']),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _secilenSehir = val;
                          _secilenIlce = null;
                          var secilenIlData = _illerListesi.firstWhere(
                            (element) => element['name'] == val,
                          );
                          _ilcelerListesi = (secilenIlData['districts'] as List)
                              .map((e) => e['name'].toString())
                              .toList();
                        });
                      },
                    ),
                    SizedBox(height: 15),

                    // İLÇE SEÇİMİ
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: "İlçe Seçiniz",
                        border: OutlineInputBorder(),
                      ),
                      value: _secilenIlce,
                      items: _secilenSehir == null
                          ? []
                          : _ilcelerListesi.map<DropdownMenuItem<String>>((
                              ilce,
                            ) {
                              return DropdownMenuItem<String>(
                                value: ilce,
                                child: Text(ilce),
                              );
                            }).toList(),
                      onChanged: _secilenSehir == null
                          ? null
                          : (val) => setState(() => _secilenIlce = val),
                    ),

                    SizedBox(height: 15),
                    TextFormField(
                      controller: _adresController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: "Açık Adres",
                        prefixIcon: Icon(Icons.home, color: Colors.orange),
                        border: OutlineInputBorder(),
                      ),
                    ),

                    SizedBox(height: 20),

                    // KONUM BUTONU
                    ElevatedButton.icon(
                      onPressed: _konumAl,
                      icon: _konumYukleniyor
                          ? SizedBox(
                              width: 10,
                              height: 10,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            )
                          : Icon(Icons.my_location),
                      label: Text(
                        _enlem == null ? "GPS Konumunu Al" : "Konum Alındı ✅",
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _enlem == null
                            ? Colors.grey
                            : Colors.green,
                      ),
                    ),

                    SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _kaydediliyor ? null : _kaydet,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                        child: Text("KAYDET", style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
