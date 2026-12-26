import 'package:flutter/material.dart';
import '../services/api_service.dart';

class DoktorSaatAyarlariEkrani extends StatefulWidget {
  final int doktorId;

  const DoktorSaatAyarlariEkrani({Key? key, required this.doktorId})
    : super(key: key);

  @override
  _DoktorSaatAyarlariEkraniState createState() =>
      _DoktorSaatAyarlariEkraniState();
}

class _DoktorSaatAyarlariEkraniState extends State<DoktorSaatAyarlariEkrani> {
  bool _yukleniyor = true;
  bool _kaydediliyor = false;

  // Varsayılan boş liste (Pazartesi'den Pazar'a)
  // Gun: 1=Pzt, 7=Paz
  List<Map<String, dynamic>> _gunler = [
    {
      "Gun": 1,
      "Ad": "Pazartesi",
      "Aktif": false,
      "Baslangic": "09:00",
      "Bitis": "17:00",
    },
    {
      "Gun": 2,
      "Ad": "Salı",
      "Aktif": false,
      "Baslangic": "09:00",
      "Bitis": "17:00",
    },
    {
      "Gun": 3,
      "Ad": "Çarşamba",
      "Aktif": false,
      "Baslangic": "09:00",
      "Bitis": "17:00",
    },
    {
      "Gun": 4,
      "Ad": "Perşembe",
      "Aktif": false,
      "Baslangic": "09:00",
      "Bitis": "17:00",
    },
    {
      "Gun": 5,
      "Ad": "Cuma",
      "Aktif": false,
      "Baslangic": "09:00",
      "Bitis": "17:00",
    },
    {
      "Gun": 6,
      "Ad": "Cumartesi",
      "Aktif": false,
      "Baslangic": "10:00",
      "Bitis": "16:00",
    },
    {
      "Gun": 7,
      "Ad": "Pazar",
      "Aktif": false,
      "Baslangic": "10:00",
      "Bitis": "16:00",
    },
  ];

  @override
  void initState() {
    super.initState();
    _saatleriGetir();
  }

  // MEVCUT AYARLARI ÇEK
  Future<void> _saatleriGetir() async {
    try {
      final data = await ApiService.get('/doktor/calisma_saatleri', queryParams: {
        'doktorId': widget.doktorId.toString(),
      });
      final kayitliSaatler = data['saatler'] as List;

      // Gelen veriyi bizim listemize eşle
      for (var kayit in kayitliSaatler) {
        int gunIndex =
            int.parse(kayit['Gun'].toString()) - 1; // 1 -> 0. index

        if (gunIndex >= 0 && gunIndex < 7) {
          setState(() {
            // --- İŞTE SİHİRLİ DOKUNUŞ BURADA ---
            // Gelen veri sayı mı, yazı mı, bool mu diye dert etme.
            // Hepsini yazıya çevir, '1' veya 'true' ise kutuyu işaretle.
            String aktifDurum = kayit['Aktif'].toString();
            _gunler[gunIndex]['Aktif'] =
                (aktifDurum == '1' || aktifDurum == 'true');

            // Saatleri işle
            _gunler[gunIndex]['Baslangic'] = kayit['BaslangicSaati']
                .toString()
                .substring(0, 5);
            _gunler[gunIndex]['Bitis'] = kayit['BitisSaati']
                .toString()
                .substring(0, 5);
          });
        }
      }
    } catch (e) {
    } finally {
      setState(() {
        _yukleniyor = false;
      });
    }
  }

  // SAAT SEÇİCİ AÇ
  Future<void> _saatSec(int index, String key) async {
    // Mevcut saati parse et
    final mevcutSaatStr = _gunler[index][key].split(":");
    final mevcutSaat = TimeOfDay(
      hour: int.parse(mevcutSaatStr[0]),
      minute: int.parse(mevcutSaatStr[1]),
    );

    final TimeOfDay? secilen = await showTimePicker(
      context: context,
      initialTime: mevcutSaat,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(alwaysUse24HourFormat: true), // 24 saat formatı
          child: child!,
        );
      },
    );

    if (secilen != null) {
      setState(() {
        // "9:5" yerine "09:05" yapmak için formatlama
        final saat = secilen.hour.toString().padLeft(2, '0');
        final dakika = secilen.minute.toString().padLeft(2, '0');
        _gunler[index][key] = "$saat:$dakika";
      });
    }
  }

  // KAYDET
  Future<void> _kaydet() async {
    setState(() {
      _kaydediliyor = true;
    });
    try {
      await ApiService.post('/doktor/calisma_saatleri', {
        'DoktorId': widget.doktorId,
        'Saatler': _gunler,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Çalışma saatleri güncellendi! ✅")),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Bağlantı hatası: $e")));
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
        title: Text("Çalışma Saatlerim"),
        backgroundColor: Colors.teal,
      ),
      body: _yukleniyor
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    itemCount: _gunler.length,
                    separatorBuilder: (c, i) => Divider(),
                    itemBuilder: (context, index) {
                      final gun = _gunler[index];
                      return CheckboxListTile(
                        activeColor: Colors.teal,
                        title: Text(
                          gun['Ad'],
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: gun['Aktif']
                            ? Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => _saatSec(index, 'Baslangic'),
                                    child: Chip(
                                      label: Text(gun['Baslangic']),
                                      backgroundColor: Colors.teal[50],
                                    ),
                                  ),
                                  Text(" - "),
                                  GestureDetector(
                                    onTap: () => _saatSec(index, 'Bitis'),
                                    child: Chip(
                                      label: Text(gun['Bitis']),
                                      backgroundColor: Colors.teal[50],
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                "Kapalı",
                                style: TextStyle(color: Colors.red),
                              ),
                        value: gun['Aktif'],
                        onChanged: (val) {
                          setState(() {
                            _gunler[index]['Aktif'] = val;
                          });
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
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
                              "PROGRAMI KAYDET",
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
