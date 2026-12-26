import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'doktor_adres_listesi.dart'; // ✅ YENİ: Listeleme sayfasına gitmek için şart

class DoktorAyarlarEkrani extends StatefulWidget {
  final int doktorId;
  final String mevcutAcilis;
  final String mevcutKm;
  final String mevcutMenzil;

  const DoktorAyarlarEkrani({
    Key? key,
    required this.doktorId,
    required this.mevcutAcilis,
    required this.mevcutKm,
    required this.mevcutMenzil,
  }) : super(key: key);

  @override
  _DoktorAyarlarEkraniState createState() => _DoktorAyarlarEkraniState();
}

class _DoktorAyarlarEkraniState extends State<DoktorAyarlarEkrani> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _acilisController;
  late TextEditingController _kmController;
  late TextEditingController _menzilController;

  bool _yukleniyor = false;

  @override
  void initState() {
    super.initState();
    // Gelen verilerle kutuları doldur
    _acilisController = TextEditingController(text: widget.mevcutAcilis);
    _kmController = TextEditingController(text: widget.mevcutKm);
    _menzilController = TextEditingController(text: widget.mevcutMenzil);
  }

  // AYARLARI KAYDETME FONKSİYONU (Fiyat & Menzil)
  Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _yukleniyor = true;
    });

    try {
      // Backend endpoint ismine dikkat et (/ayarlar_guncelle veya /ayarlar)
      await ApiService.post('/doktor/ayarlar_guncelle', {
        'DoktorId': widget.doktorId,
        'AcilisUcreti': double.parse(_acilisController.text),
        'KmBasiUcret': double.parse(_kmController.text),
        'MaksimumMesafeKM': int.parse(_menzilController.text),
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Tarifeniz Güncellendi! ✅")));

      // GERİ DÖNERKEN YENİ VERİLERİ DE GÖTÜR (Ana sayfa güncellensin diye)
      Navigator.pop(context, {
        'AcilisUcreti': _acilisController.text,
        'KmBasiUcret': _kmController.text,
        'MaksimumMesafeKM': _menzilController.text,
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Bağlantı Hatası: $e")));
    } finally {
      setState(() {
        _yukleniyor = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Tarife ve Konum"),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- ✅ YENİ BÖLÜM: ADRES YÖNETİMİ ---
              Text(
                "Hizmet Noktaları",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal[800],
                ),
              ),
              Text(
                "Klinik, ev veya freelance çalışma alanlarınızı buradan yönetin.",
                style: TextStyle(color: Colors.grey[600]),
              ),
              SizedBox(height: 10),

              // ADRESLERİM BUTONU (KART ŞEKLİNDE)
              Card(
                color: Colors.blue[50], // Mavi tonla dikkat çeksin
                elevation: 3,
                margin: EdgeInsets.only(bottom: 20),
                child: ListTile(
                  leading: Icon(Icons.map, color: Colors.blue, size: 36),
                  title: Text(
                    "Adreslerim / Konumlarım",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "Kayıtlı adresleri gör, düzenle veya yeni ekle.",
                  ),
                  trailing: Icon(Icons.arrow_forward_ios, size: 18),
                  onTap: () {
                    // Listeleme ekranına git
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DoktorAdresListesi(),
                      ),
                    );
                  },
                ),
              ),

              Divider(thickness: 2), // Ayırıcı çizgi
              SizedBox(height: 10),

              // --- MEVCUT BÖLÜM: LOJİSTİK VE FİYATLANDIRMA ---
              Text(
                "Fiyatlandırma Ayarları",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal[800],
                ),
              ),
              SizedBox(height: 20),

              // 1. AÇILIŞ ÜCRETİ
              _buildInputCard(
                controller: _acilisController,
                label: "Açılış Ücreti (TL)",
                desc: "Araca binip kontağı çevirme maliyetiniz.",
                icon: Icons.start,
              ),

              // 2. KM BAŞI ÜCRET
              _buildInputCard(
                controller: _kmController,
                label: "Km Başına Ücret (TL)",
                desc: "Gideceğiniz her km için eklenecek tutar.",
                icon: Icons.add_road,
              ),

              // 3. MAKSİMUM MENZİL
              _buildInputCard(
                controller: _menzilController,
                label: "Maksimum Menzil (KM)",
                desc: "Bulunduğunuz yerden en fazla kaç km uzağa gidersiniz?",
                icon: Icons.map,
                isInt: true,
              ),

              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _yukleniyor ? null : _kaydet,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                  child: _yukleniyor
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text(
                          "TARİFEYİ KAYDET",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Kart Tasarımı (Değişmedi)
  Widget _buildInputCard({
    required TextEditingController controller,
    required String label,
    required String desc,
    required IconData icon,
    bool isInt = false,
  }) {
    return Card(
      elevation: 3,
      margin: EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            ListTile(
              leading: Icon(icon, color: Colors.teal, size: 30),
              title: Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(desc),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8,
              ),
              child: TextFormField(
                controller: controller,
                keyboardType: TextInputType.number,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  suffixText: isInt ? "KM" : "TL",
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) return "Boş bırakılamaz";
                  return null;
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
