import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'doktor_hizmetleri.dart';
import 'doktor_ayarlar_ekrani.dart';
import 'doktor_saat_ayarlari.dart';
import '../services/session_timeout_service.dart';
import '../services/auth_service.dart';
import 'package:geolocator/geolocator.dart'; // Konum için
import '../services/api_service.dart'; // Sunucuya göndermek için

class DoktorAnaSayfasi extends StatefulWidget {
  final Map<String, dynamic> doktorBilgileri;

  const DoktorAnaSayfasi({Key? key, required this.doktorBilgileri})
    : super(key: key);

  @override
  _DoktorAnaSayfasiState createState() => _DoktorAnaSayfasiState();
}

class _DoktorAnaSayfasiState extends State<DoktorAnaSayfasi> {
  // ONAY DURUMUNU BURADA TUTACAĞIZ
  late int _onayDurumu;

  bool _konumYukleniyor = false; // Butonun içinde dönen çark için

  @override
  void initState() {
    super.initState();

    // Veritabanından gelen onay bilgisini al
    _onayDurumu = int.parse(widget.doktorBilgileri['Onaylandi'].toString());

    // 15 dakika timeout kontrolünü başlat
    SessionTimeoutService.start(context);
  }

  @override
  void dispose() {
    // Timeout kontrolünü durdur
    SessionTimeoutService.stop();
    super.dispose();
  }

  // --- KONUM GÜNCELLEME FONKSİYONU ---
  Future<void> _konumuGuncelle() async {
    setState(() {
      _konumYukleniyor = true;
    });

    try {
      // 1. İZİN KONTROLÜ
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Konum izni reddedildi.')));
          setState(() {
            _konumYukleniyor = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Konum izni kalıcı olarak engellendi. Ayarlardan açmalısınız.',
            ),
          ),
        );
        setState(() {
          _konumYukleniyor = false;
        });
        return;
      }

      // 2. KONUMU AL (GPS)
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );


      // 3. API'YE GÖNDER
      await ApiService.post('/doktor/konum', {
        'Enlem': position.latitude,
        'Boylam': position.longitude,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Konumunuz başarıyla güncellendi! ✅'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata oluştu: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {
        _konumYukleniyor = false;
      });
    }
  }



  // --- ONAYSIZ DOKTOR EKRANI ---
  Widget _buildOnaysizEkran() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_clock, size: 80, color: Colors.orange),
            SizedBox(height: 20),
            Text(
              "Hesabınız Henüz Onaylanmadı",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 10),
            Text(
              "Veteriner Hekim olduğunuzu doğrulamak için lütfen diplomanızı veya hekim kimlik kartınızı yükleyiniz.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),
            SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Belge Yükleme Ekranı Yakında...")),
                );
              },
              icon: Icon(Icons.upload_file),
              label: Text("Belge Yükle"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[800],
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),
            SizedBox(height: 20),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("Çıkış Yap", style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }

  // --- ONAYLI DOKTOR EKRANI (DÜZENLENDİ) ---
  Widget _buildOnayliEkran() {
    return Column(
      children: [
        // 📅 2. TAKVİM VE DİĞER İÇERİKLER
        Expanded(
          child: Center(child: Text("Takvim ve Randevular Burada Görünecek")),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Hekim Paneli"),
        backgroundColor: _onayDurumu == 1 ? Colors.green : Colors.orange,
        actions: [
          IconButton(
            icon: Icon(Icons.medical_services_outlined),
            tooltip: "Hizmetlerim",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DoktorHizmetleriEkrani(
                    doktorId: int.parse(
                      widget.doktorBilgileri['Id'].toString(),
                    ),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.access_time_filled),
            tooltip: "Mesai Saatlerim",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DoktorSaatAyarlariEkrani(
                    doktorId: int.parse(
                      widget.doktorBilgileri['Id'].toString(),
                    ),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () async {
              final sonuc = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DoktorAyarlarEkrani(
                    doktorId: int.parse(
                      widget.doktorBilgileri['Id'].toString(),
                    ),
                    mevcutAcilis:
                        widget.doktorBilgileri['AcilisUcreti']?.toString() ??
                        '0',
                    mevcutKm:
                        widget.doktorBilgileri['KmBasiUcret']?.toString() ??
                        '0',
                    mevcutMenzil:
                        widget.doktorBilgileri['MaksimumMesafeKM']
                            ?.toString() ??
                        '20',
                  ),
                ),
              );

              if (sonuc != null) {
                setState(() {
                  widget.doktorBilgileri['AcilisUcreti'] =
                      sonuc['AcilisUcreti'];
                  widget.doktorBilgileri['KmBasiUcret'] = sonuc['KmBasiUcret'];
                  widget.doktorBilgileri['MaksimumMesafeKM'] =
                      sonuc['MaksimumMesafeKM'];
                });
              }
            },
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: _onayDurumu == 1 ? _buildOnayliEkran() : _buildOnaysizEkran(),
      floatingActionButton: _onayDurumu == 1
          ? FloatingActionButton(onPressed: () {}, child: Icon(Icons.add))
          : null,
    );
  }
}
