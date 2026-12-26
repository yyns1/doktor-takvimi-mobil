import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';
import '../doktor/doktor_detay_sayfasi.dart';

class RandevularimSayfasi extends StatefulWidget {
  final int hastaId;

  const RandevularimSayfasi({Key? key, required this.hastaId})
    : super(key: key);

  @override
  _RandevularimSayfasiState createState() => _RandevularimSayfasiState();
}

class _RandevularimSayfasiState extends State<RandevularimSayfasi> {
  bool _yukleniyor = true;
  List<dynamic> _gelecekRandevular = [];
  List<dynamic> _gecmisRandevular = [];
  String _hataMesaji = '';

  @override
  void initState() {
    super.initState();
    _randevulariGetir();
  }

  Future<void> _randevulariGetir() async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = '';
    });

    try {
      final data = await ApiService.get(
        '/randevular/hasta',
        queryParams: {'hastaId': widget.hastaId.toString()},
      );

      final List<dynamic> tumRandevular = data is List ? data : [];

      // Randevuları Geçmiş ve Gelecek olarak ayır
      final simdi = DateTime.now();
      _gelecekRandevular = [];
      _gecmisRandevular = [];

      for (var randevu in tumRandevular) {
        final tarih = DateTime.parse(randevu['tarih']);
        if (tarih.isAfter(simdi)) {
          _gelecekRandevular.add(randevu);
        } else {
          _gecmisRandevular.add(randevu);
        }
      }

      // Geçmiş randevuları tarihe göre tersten sırala (en yeni geçmiş en üstte)
      _gecmisRandevular.sort(
        (a, b) =>
            DateTime.parse(b['tarih']).compareTo(DateTime.parse(a['tarih'])),
      );

      setState(() {
        _yukleniyor = false;
      });
    } catch (e) {
      setState(() {
        _hataMesaji = 'Bağlantı hatası: $e';
        _yukleniyor = false;
      });
    }
  }

  Future<void> _randevuIptal(int randevuId) async {
    bool eminMi =
        await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Randevu İptali'),
            content: Text(
              'Bu randevuyu iptal etmek istediğinize emin misiniz?',
            ),
            actions: [
              TextButton(
                child: Text('Vazgeç'),
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
              ElevatedButton(
                child: Text('Evet, İptal Et'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ],
          ),
        ) ??
        false;

    if (!eminMi) return;

    setState(() {
      _yukleniyor = true;
    });

    try {
      await ApiService.post('/randevular/iptal', {
        'randevuId': randevuId,
        'hastaId': widget.hastaId,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Randevu iptal edildi.'),
          backgroundColor: Colors.green,
        ),
      );
      _randevulariGetir(); // Listeyi yenile
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
      );
      setState(() {
        _yukleniyor = false;
      });
    }
  }

  // Doktor detayına gitmek için yardımcı fonksiyon
  void _doktorDetayinaGit(Map<String, dynamic> randevu) {
    final doktorVerisi = {
      'Id': randevu['doktorId'],
      'AdSoyad': randevu['doktorAdi'],
      'UzmanlikAlani': randevu['uzmanlik'],
      'Sehir': randevu['sehir'],
      'Adres': randevu['adres'],

      // ARTIK GERÇEK VERİLERİ YOLLUYORUZ:
      'Telefon': randevu['telefon'] ?? 'Belirtilmemiş',
      'Email': randevu['email'] ?? 'Belirtilmemiş',
      'Hakkinda': randevu['hakkinda'] ?? 'Bilgi yok.',
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DoktorDetaySayfasi(
          doktor: doktorVerisi,
          hastaBilgileri: {'Id': widget.hastaId},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Randevularım')),
      body: _yukleniyor
          ? Center(child: CircularProgressIndicator())
          : _hataMesaji.isNotEmpty
          ? Center(child: Text(_hataMesaji))
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- GELECEK RANDEVULAR ---
                  Text(
                    "Gelecek Randevularım",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[800],
                    ),
                  ),
                  SizedBox(height: 10),

                  if (_gelecekRandevular.isEmpty)
                    Text(
                      "Gelecek randevunuz yok.",
                      style: TextStyle(color: Colors.grey),
                    ),

                  ..._gelecekRandevular
                      .map(
                        (randevu) =>
                            _buildRandevuKarti(randevu, gelecekMi: true),
                      )
                      .toList(),

                  SizedBox(height: 30),
                  Divider(thickness: 2),
                  SizedBox(height: 10),

                  // --- GEÇMİŞ RANDEVULAR ---
                  Text(
                    "Geçmiş Randevularım",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: 10),

                  if (_gecmisRandevular.isEmpty)
                    Text(
                      "Geçmiş randevunuz yok.",
                      style: TextStyle(color: Colors.grey),
                    ),

                  ..._gecmisRandevular
                      .map(
                        (randevu) =>
                            _buildRandevuKarti(randevu, gelecekMi: false),
                      )
                      .toList(),
                ],
              ),
            ),
    );
  }

  Widget _buildRandevuKarti(
    Map<String, dynamic> randevu, {
    required bool gelecekMi,
  }) {
    final tarih = DateTime.parse(randevu['tarih']);

    return Card(
      elevation: 3,
      margin: EdgeInsets.only(bottom: 12),
      color: gelecekMi ? Colors.green[50] : Colors.grey[200],
      child: InkWell(
        onTap: () {
          _doktorDetayinaGit(randevu);
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              // Sol taraf (İkon ve Bilgiler)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.person,
                          color: gelecekMi ? Colors.green : Colors.grey,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Dr. ${randevu['doktorAdi']}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text('${randevu['uzmanlik']} - ${randevu['sehir']}'),
                    SizedBox(height: 4),
                    Text(
                      DateFormat('d MMMM yyyy, HH:mm', 'tr_TR').format(tarih),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: gelecekMi ? Colors.black : Colors.grey[600],
                      ),
                    ),
                    if (randevu['adres'] != null)
                      Text(
                        randevu['adres'],
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                  ],
                ),
              ),
              // Sağ Taraf
              if (gelecekMi)
                IconButton(
                  icon: Icon(Icons.cancel, color: Colors.red, size: 30),
                  tooltip: 'Randevuyu İptal Et',
                  onPressed: () =>
                      _randevuIptal(int.parse(randevu['randevuId'])),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
