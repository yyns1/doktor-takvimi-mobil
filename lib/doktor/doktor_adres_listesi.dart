import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'doktor_adres_ekle.dart'; // Senin yaptığın ekleme sayfası

class DoktorAdresListesi extends StatefulWidget {
  @override
  _DoktorAdresListesiState createState() => _DoktorAdresListesiState();
}

class _DoktorAdresListesiState extends State<DoktorAdresListesi> {
  List<dynamic> _adresler = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _adresleriGetir();
  }

  // API'den Adresleri Çek
  Future<void> _adresleriGetir() async {
    setState(() {
      _yukleniyor = true;
    });
    try {
      final response = await ApiService.get('/adres/liste?tip=Doktor');
      setState(() {
        _adresler = response['adresler'];
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Hata: $e")));
    } finally {
      setState(() {
        _yukleniyor = false;
      });
    }
  }

  // API'den Adres Sil
  Future<void> _adresSil(String id) async {
    // Emin misin diye soralım
    bool? onay = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Adresi Sil"),
        content: Text("Bu adresi silmek istediğinize emin misiniz?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text("İptal"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text("SİL", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (onay == true) {
      try {
        await ApiService.delete('/adres/sil?id=$id&tip=Doktor');
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Adres silindi. 🗑️")));
        _adresleriGetir(); // Listeyi yenile
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Silinemedi: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Hizmet Noktalarım"),
        backgroundColor: Colors.teal,
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        child: Icon(Icons.add_location_alt),
        onPressed: () async {
          // Ekleme sayfasına git, dönüşte true gelirse listeyi yenile
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DoktorAdresEkle()),
          );
          if (result == true) {
            _adresleriGetir();
          }
        },
      ),

      body: _yukleniyor
          ? Center(child: CircularProgressIndicator())
          : _adresler.isEmpty
          ? Center(
              child: Text(
                "Henüz adres eklemediniz.",
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(10),
              itemCount: _adresler.length,
              itemBuilder: (context, index) {
                final adres = _adresler[index];
                bool isKlinik = adres['KlinikAdi'] != null;

                return Card(
                  margin: EdgeInsets.only(bottom: 10),
                  elevation: 3,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isKlinik
                          ? Colors.blue[100]
                          : Colors.orange[100],
                      child: Icon(
                        isKlinik ? Icons.local_hospital : Icons.home_work,
                        color: isKlinik ? Colors.blue : Colors.orange,
                      ),
                    ),
                    title: Text(
                      adres['Baslik'] ?? "",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (isKlinik)
                          Text(
                            "🏥 ${adres['KlinikAdi']}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.teal,
                            ),
                          ),
                        Text(
                          "${adres['AcikAdres']} - ${adres['Ilce']}/${adres['Sehir']}",
                        ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _adresSil(adres['Id'].toString()),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
