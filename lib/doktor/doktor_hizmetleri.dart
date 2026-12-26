import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'doktor_hizmet_ekle.dart'; // Ekleme ekranını import ettik

class DoktorHizmetleriEkrani extends StatefulWidget {
  final int doktorId;

  const DoktorHizmetleriEkrani({Key? key, required this.doktorId})
    : super(key: key);

  @override
  _DoktorHizmetleriEkraniState createState() => _DoktorHizmetleriEkraniState();
}

class _DoktorHizmetleriEkraniState extends State<DoktorHizmetleriEkrani> {
  List<dynamic> _benimHizmetlerim = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _hizmetlerimiGetir();
  }

  // DOKTORUN KENDİ EKLEDİĞİ HİZMETLERİ ÇEK
  Future<void> _hizmetlerimiGetir() async {
    setState(() {
      _yukleniyor = true;
    });
    try {
      final data = await ApiService.get('/doktor/hizmet_yonetimi', queryParams: {
        'doktorId': widget.doktorId.toString(),
      });
      setState(() {
        _benimHizmetlerim = data['doktor_hizmetleri'];
        _yukleniyor = false;
      });
    } catch (e) {
      setState(() {
        _yukleniyor = false;
      });
    }
  }

  // HİZMET SİL
  Future<void> _hizmetSil(String id) async {
    try {
      await ApiService.delete('/doktor/hizmet_yonetimi?id=$id');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Hizmet silindi.")));
      _hizmetlerimiGetir(); // Listeyi yenile
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Hata: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Hizmet Menüm"), backgroundColor: Colors.teal),

      // EKLEME BUTONU
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // Ekleme ekranına git, dönüşte 'true' gelirse listeyi yenile
          final yenile = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  DoktorHizmetEkleEkrani(doktorId: widget.doktorId),
            ),
          );
          if (yenile == true) {
            _hizmetlerimiGetir();
          }
        },
        label: Text("Hizmet Ekle"),
        icon: Icon(Icons.add),
        backgroundColor: Colors.teal,
      ),

      body: _yukleniyor
          ? Center(child: CircularProgressIndicator())
          : _benimHizmetlerim.isEmpty
          ? Center(
              child: Text(
                "Henüz hiç hizmet eklemediniz.\n'+' butonuna basarak ekleyin.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: EdgeInsets.all(10),
              itemCount: _benimHizmetlerim.length,
              itemBuilder: (context, index) {
                final hizmet = _benimHizmetlerim[index];
                return Card(
                  elevation: 3,
                  margin: EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.teal[100],
                      child: Icon(Icons.vaccines, color: Colors.teal),
                    ),
                    title: Text(
                      hizmet['HizmetAdi'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hizmet['Kategori'],
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        if (hizmet['Aciklama'] != null &&
                            hizmet['Aciklama'] != '')
                          Text(
                            hizmet['Aciklama'],
                            style: TextStyle(fontStyle: FontStyle.italic),
                          ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "${hizmet['Fiyat']} TL",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                            fontSize: 16,
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _hizmetSil(hizmet['Id'].toString()),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
