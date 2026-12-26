import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'doktor_detay_sayfasi.dart';

// 1. Bu sayfayı 'Stateless'dan 'Stateful'a çevirdik
class DoktorAramaSonuclariEkrani extends StatefulWidget {
  // Filtreler hâlâ parametre olarak geliyor
  final String secilenUzmanlik;
  final String secilenSehir;
  final Map<String, dynamic> hastaBilgileri;

  const DoktorAramaSonuclariEkrani({
    Key? key,
    required this.secilenUzmanlik,
    required this.secilenSehir,
    required this.hastaBilgileri,
  }) : super(key: key);

  @override
  _DoktorAramaSonuclariEkraniState createState() =>
      _DoktorAramaSonuclariEkraniState();
}

class _DoktorAramaSonuclariEkraniState
    extends State<DoktorAramaSonuclariEkrani> {
  // 2. "State" (Durum) değişkenlerini tanımladık
  bool _yukleniyor = true; // Sayfa ilk açıldığında yükleniyor olacak
  List<dynamic> _doktorListesi = []; // Gelen doktorları bu listede tutacağız
  String _hataMesaji = ''; // Bir hata olursa göstermek için

  // 3. initState: Sayfa ilk açıldığında bir kez çalışan fonksiyon (Form_Load gibi)
  @override
  void initState() {
    super.initState();
    // Sayfa açılır açılmaz API'den doktorları getirme fonksiyonunu çağır
    _doktorlariGetir();
  }

  // 4. API'ye istek atacak ana fonksiyon
  Future<void> _doktorlariGetir() async {
    try {
      final data = await ApiService.get(
        '/doktorlar/ara',
        queryParams: {
          'uzmanlik': widget.secilenUzmanlik,
          'sehir': widget.secilenSehir,
        },
      );

      // State'i (durumu) güncelle
      setState(() {
        _doktorListesi = data is List ? data : [];
        _yukleniyor = false;
      });
    } catch (e) {
      // İnternet yoksa veya API sunucusu (Dart Frog) çalışmıyorsa
      setState(() {
        _hataMesaji = 'Sunucuya bağlanılamadı: $e';
        _yukleniyor = false;
      });
    }
  }

  // 5. Arayüzü (build) güncelledik
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.secilenSehir} - ${widget.secilenUzmanlik}"),
      ),

      // body: Duruma göre farklı widget'lar göstereceğiz
      body: _buildBody(),
    );
  }

  // body'yi oluşturacak yardımcı fonksiyon
  Widget _buildBody() {
    if (_yukleniyor) {
      // Durum 1: Veri hâlâ yükleniyorsa
      return Center(child: CircularProgressIndicator());
    }

    if (_hataMesaji.isNotEmpty) {
      // Durum 2: Bir hata oluştuysa
      return Center(
        child: Text(_hataMesaji, style: TextStyle(color: Colors.red)),
      );
    }

    if (_doktorListesi.isEmpty) {
      // Durum 3: Veri geldi ama liste boşsa (0 doktor bulundu)
      return Center(
        child: Text(
          'Bu kriterlere uyan doktor bulunamadı.',
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    // Durum 4: Veri geldi ve listede doktorlar varsa
    // ListView.builder: Performanslı liste oluşturucu
    return ListView.builder(
      itemCount: _doktorListesi.length, // Listede kaç doktor varsa o kadar
      itemBuilder: (context, index) {
        final doktor = _doktorListesi[index] as Map<String, dynamic>;

        // Attığın resimdeki gibi "Kart" tasarımı
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: ListTile(
            contentPadding: EdgeInsets.all(10),
            // TODO: Fotoğrafı ekleyeceğiz (Şimdilik ikon)
            leading: Icon(Icons.person_pin, size: 50, color: Colors.blue),

            // Doktor Adı
            title: Text(
              doktor['AdSoyad'] ?? 'Doktor Adı',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            // Uzmanlık ve Şehir
            subtitle: Text(
              "${doktor['UzmanlikAlani'] ?? ''}\n${doktor['Sehir'] ?? ''}\n${doktor['Hakkinda'] ?? ''}",
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),

            // Oku göster (sonraki adımda detaylara gitmek için)
            trailing: Icon(Icons.keyboard_arrow_right),

            onTap: () {
              // TODO: Bu karta tıklandığında, doktorun tam detay
              // (ve o karmaşık randevu saatleri) sayfasına git
              //print("${doktor['AdSoyad']} kartına tıklandı.");
              Navigator.push(
                context,
                MaterialPageRoute(
                  // Yeni sayfayı oluştur ve 'doktor' verisini ona yolla
                  builder: (context) => DoktorDetaySayfasi(
                    doktor: doktor,
                    hastaBilgileri: widget.hastaBilgileri,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
