import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/session_timeout_service.dart';
import '../doktor/doktor_listesi_ekrani.dart';
import 'hasta_adres_listesi.dart';

class HastaAnaSayfa extends StatefulWidget {
  final Map<String, dynamic> hastaBilgileri;

  const HastaAnaSayfa({Key? key, required this.hastaBilgileri})
    : super(key: key);

  @override
  _HastaAnaSayfaState createState() => _HastaAnaSayfaState();
}

class _HastaAnaSayfaState extends State<HastaAnaSayfa> {
  bool _yukleniyor = true;
  List<String> _kategoriler = []; // Sadece kategori isimlerini tutacağız

  @override
  void initState() {
    super.initState();
    // 15 dakika timeout kontrolünü başlat
    SessionTimeoutService.start(context);
    _kategorileriGetir();
  }

  @override
  void dispose() {
    // Timeout kontrolünü durdur
    SessionTimeoutService.stop();
    super.dispose();
  }

  // API'den Hizmetleri Çekip Kategorileri Ayıklıyoruz
  Future<void> _kategorileriGetir() async {
    try {
      final data = await ApiService.get('/hizmetler');
      final tumHizmetler = data['hizmetler'] as List;

      // Tüm hizmetlerden sadece Kategori isimlerini alıp tekilleştiriyoruz (Set)
      final kategoriSeti = tumHizmetler
          .map((e) => e['Kategori'].toString())
          .toSet();

      setState(() {
        _kategoriler = kategoriSeti.toList();
        _yukleniyor = false;
      });
    } catch (e) {
      setState(() {
        _yukleniyor = false;
      });
    }
  }

  // Kategori ismine göre ikon seçen yardımcı fonksiyon
  IconData _ikonSec(String kategori) {
    if (kategori.contains("Aşı")) return Icons.vaccines;
    if (kategori.contains("İlaç")) return Icons.medication;
    if (kategori.contains("Bakım")) return Icons.content_cut; // Makas
    if (kategori.contains("Yara")) return Icons.healing;
    if (kategori.contains("Tanı")) return Icons.monitor_heart;
    if (kategori.contains("Danışmanlık")) return Icons.pets;
    if (kategori.contains("Çiftlik")) return Icons.agriculture;
    if (kategori.contains("Ev")) return Icons.home_filled;
    return Icons.medical_services; // Varsayılan
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Merhaba, ${widget.hastaBilgileri['Ad']}",
              style: TextStyle(fontSize: 16),
            ),
            Text(
              "Patili dostumuzun neye ihtiyacı var?",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: Icon(Icons.location_on),
            tooltip: 'Adreslerim',
            onPressed: () {
              // Adres Listesi ekranını aç
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HastaAdresListesi()),
              );
            },
          ),

          IconButton(icon: Icon(Icons.shopping_cart), onPressed: () {}),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: _yukleniyor
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(10.0),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Yan yana 2 kutu
                  childAspectRatio: 1.3, // Kutuların en/boy oranı
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _kategoriler.length,
                itemBuilder: (context, index) {
                  final kategoriAdi = _kategoriler[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DoktorListesiEkrani(
                            kategori: kategoriAdi,
                            hastaBilgileri: widget.hastaBilgileri,
                          ),
                        ),
                      );
                    },
                    child: Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      color: Colors.white,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _ikonSec(kategoriAdi),
                            size: 40,
                            color: Colors.teal,
                          ),
                          SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8.0,
                            ),
                            child: Text(
                              kategoriAdi,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.teal[800],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
