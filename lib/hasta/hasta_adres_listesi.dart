// lib/hasta/hasta_adres_listesi.dart

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'hasta_adres_ekle.dart';

class HastaAdresListesi extends StatefulWidget {
  @override
  _HastaAdresListesiState createState() => _HastaAdresListesiState();
}

class _HastaAdresListesiState extends State<HastaAdresListesi> {
  List<dynamic> _adresler = [];
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _adresleriGetir();
  }

  Future<void> _adresleriGetir() async {
    setState(() {
      _yukleniyor = true;
    });
    try {
      // 👈 TİP=HASTA DİYE BELİRTİYORUZ
      final response = await ApiService.get('/adres/liste?tip=Hasta');
      setState(() {
        _adresler = response['adresler'];
      });
    } catch (e) {
    } finally {
      setState(() {
        _yukleniyor = false;
      });
    }
  }

  Future<void> _adresSil(String id) async {
    try {
      // 👈 SİLERKEN DE TİP=HASTA DİYORUZ
      await ApiService.delete('/adres/sil?id=$id&tip=Hasta');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Silindi.")));
      _adresleriGetir();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Hata: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Adreslerim"), backgroundColor: Colors.orange),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        child: Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => HastaAdresEkle()),
          );
          if (result == true) _adresleriGetir();
        },
      ),
      body: _yukleniyor
          ? Center(child: CircularProgressIndicator())
          : _adresler.isEmpty
          ? Center(child: Text("Henüz adres eklemediniz."))
          : ListView.builder(
              itemCount: _adresler.length,
              itemBuilder: (context, index) {
                final adres = _adresler[index];
                return Card(
                  child: ListTile(
                    leading: Icon(Icons.home, color: Colors.orange),
                    title: Text(
                      adres['Baslik'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("${adres['Sehir']} / ${adres['Ilce']}"),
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
