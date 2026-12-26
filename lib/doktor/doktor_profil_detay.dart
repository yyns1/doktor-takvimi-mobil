import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../hasta/ozet_onay_ekrani.dart';

class DoktorProfilDetayEkrani extends StatefulWidget {
  final Map<String, dynamic> doctor; // Doktorun kimlik bilgileri
  final Map<String, dynamic> hastaBilgileri; // Siparişi veren hasta

  const DoktorProfilDetayEkrani({
    Key? key,
    required this.doctor,
    required this.hastaBilgileri,
  }) : super(key: key);

  @override
  _DoktorProfilDetayEkraniState createState() =>
      _DoktorProfilDetayEkraniState();
}

class _DoktorProfilDetayEkraniState extends State<DoktorProfilDetayEkrani> {
  List<dynamic> _hizmetler = [];
  List<dynamic> _secilenHizmetler = []; // Sepetimiz bu
  bool _yukleniyor = true;

  @override
  void initState() {
    super.initState();
    _doktorunMenusunGetir();
  }

  Future<void> _doktorunMenusunGetir() async {
    try {
      final data = await ApiService.get(
        '/doktor/hizmet_yonetimi',
        queryParams: {'doktorId': widget.doctor['Id'].toString()},
      );
      setState(() {
        _hizmetler = data['doktor_hizmetleri'];
        _yukleniyor = false;
      });
    } catch (e) {
      setState(() {
        _yukleniyor = false;
      });
    }
  }

  // Toplam Tutar Hesaplama (Hizmetler + Açılış Ücreti)
  double _toplamTutarHesapla() {
    double hizmetToplami = 0;
    for (var h in _secilenHizmetler) {
      hizmetToplami += double.parse(h['Fiyat'].toString());
    }
    // Açılış ücretini de ekliyoruz (Kontağı çevirme parası)
    double acilis = double.parse(widget.doctor['AcilisUcreti'].toString());
    return hizmetToplami + acilis;
  }

  void _sepeteEkleCikar(dynamic hizmet, bool? secildi) {
    setState(() {
      if (secildi == true) {
        _secilenHizmetler.add(hizmet);
      } else {
        _secilenHizmetler.removeWhere(
          (element) => element['Id'] == hizmet['Id'],
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.doctor['Ad']} ${widget.doctor['Soyad']}"),
        backgroundColor: Colors.teal,
      ),

      // ALT BAR: TOPLAM FİYAT VE DEVAM BUTONU
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Toplam Tahmini", style: TextStyle(color: Colors.grey)),
                Text(
                  "${_toplamTutarHesapla()} TL",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
                Text(
                  "+ Mesafe Ücreti",
                  style: TextStyle(fontSize: 10, color: Colors.red),
                ),
              ],
            ),
            ElevatedButton(
              onPressed: _secilenHizmetler.isEmpty
                  ? null // Hiçbir şey seçmediyse buton pasif
                  : () {
                      // SONRAKİ ADIMA (ÖZET EKRANI) GİT
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => OzetOnayEkrani(
                            doktor: widget.doctor,
                            secilenHizmetler: _secilenHizmetler,
                            tahminiTutar: _toplamTutarHesapla(),
                            hastaBilgileri: widget.hastaBilgileri,
                          ),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              ),
              child: Text(
                "DEVAM ET",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          // DOKTOR BİLGİ KARTI
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.teal[50],
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.teal,
                  child: Text(
                    widget.doctor['Ad'][0],
                    style: TextStyle(color: Colors.white, fontSize: 24),
                  ),
                ),
                SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Açılış Ücreti: ${widget.doctor['AcilisUcreti']} TL",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "Km Başı: ${widget.doctor['KmBasiUcret']} TL",
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    Text(
                      "Maksimum Menzil: ${widget.doctor['MaksimumMesafeKM']} KM",
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Divider(height: 1),

          // HİZMET LİSTESİ (MENÜ)
          Expanded(
            child: _yukleniyor
                ? Center(child: CircularProgressIndicator())
                : _hizmetler.isEmpty
                ? Center(child: Text("Bu hekim henüz hizmet eklememiş."))
                : ListView.builder(
                    itemCount: _hizmetler.length,
                    itemBuilder: (context, index) {
                      final hizmet = _hizmetler[index];
                      final bool seciliMi = _secilenHizmetler.any(
                        (element) => element['Id'] == hizmet['Id'],
                      );

                      return CheckboxListTile(
                        activeColor: Colors.teal,
                        title: Text(
                          hizmet['HizmetAdi'],
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(hizmet['Aciklama'] ?? ''),
                        secondary: Text(
                          "${hizmet['Fiyat']} TL",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        value: seciliMi,
                        onChanged: (bool? deger) {
                          _sepeteEkleCikar(hizmet, deger);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
