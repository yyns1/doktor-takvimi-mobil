// lib/hasta/doktor_listesi_ekrani.dart

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart'; // Konum için şart
import '../services/api_service.dart';
import 'doktor_detay_sayfasi.dart'; // Doktor detayına gitmek için (Varsa)

class DoktorListesiEkrani extends StatefulWidget {
  final String kategori; // Örn: "Aşı"
  final Map<String, dynamic> hastaBilgileri;

  const DoktorListesiEkrani({
    Key? key,
    required this.kategori,
    required this.hastaBilgileri,
  }) : super(key: key);

  @override
  _DoktorListesiEkraniState createState() => _DoktorListesiEkraniState();
}

class _DoktorListesiEkraniState extends State<DoktorListesiEkrani> {
  bool _yukleniyor = true;
  String? _hataMesaji;
  List<dynamic> _doktorlar = [];

  @override
  void initState() {
    super.initState();
    _konumAlVeDoktorlariGetir();
  }

  // 1. ÖNCE KONUMU AL, SONRA API'YE SOR
  Future<void> _konumAlVeDoktorlariGetir() async {
    try {
      // --- A. Konum İzni ve Alma İşlemi ---
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _hataMesaji =
                "Konum izni verilmediği için yakındaki doktorları bulamıyoruz.";
            _yukleniyor = false;
          });
          return;
        }
      }

      // Konumu al (GPS)
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // --- B. Backend'e İstek At (SENARYO 3) ---
      // Hem Kategori hem de Koordinat gönderiyoruz.
      // Backend (ara/index.dart) bunları alıp mesafeyi hesaplayacak.

      final response = await ApiService.get(
        '/ara?kategori=${widget.kategori}&enlem=${position.latitude}&boylam=${position.longitude}',
      );

      setState(() {
        _doktorlar = response['doktorlar'];
        _yukleniyor = false;
      });
    } catch (e) {
      setState(() {
        _hataMesaji = "Sunucuya bağlanırken hata oluştu.";
        _yukleniyor = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.kategori} Hizmeti Verenler"),
        backgroundColor: Colors.teal,
      ),
      body: _yukleniyor
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 15),
                  Text("Konumunuz alınıyor ve doktorlar taranıyor..."),
                ],
              ),
            )
          : _hataMesaji != null
          ? Center(
              child: Text(_hataMesaji!, style: TextStyle(color: Colors.red)),
            )
          : _doktorlar.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  "Malesef yakınınızda '${widget.kategori}' hizmeti veren ve menzili size yeten bir veteriner bulunamadı.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(10),
              itemCount: _doktorlar.length,
              itemBuilder: (context, index) {
                final doktor = _doktorlar[index];
                return _buildDoktorKarti(doktor);
              },
            ),
    );
  }

  Widget _buildDoktorKarti(Map<String, dynamic> doktor) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                // Profil Resmi (Varsayılan İkon)
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.teal.shade100,
                  child: Icon(Icons.person, size: 35, color: Colors.teal),
                ),
                SizedBox(width: 15),
                // Bilgiler
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${doktor['Ad']} ${doktor['Soyad']}",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal[800],
                        ),
                      ),
                      Text(doktor['Uzmanlik'] ?? "Veteriner Hekim"),
                      SizedBox(height: 5),

                      // 📍 MESAFE GÖSTERGESİ (API'den geliyor)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.near_me, size: 16, color: Colors.orange),
                            SizedBox(width: 4),
                            Text(
                              doktor['Mesafe'] ?? "Bilinmiyor", // Örn: "3.5 KM"
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange[800],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Tahmini Ücret (API hesaplayıp gönderiyor)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Tahmini Yol Ücreti",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      "${doktor['TahminiUcret'] ?? '?'} ₺",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () {
                    // Detay sayfasına git (Randevu almak için)
                    /*
                    Navigator.push(context, MaterialPageRoute(
                      builder: (context) => DoktorDetaySayfasi(doktorId: doktor['Id'])
                    ));
                    */
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                  child: Text("Profili İncele"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
