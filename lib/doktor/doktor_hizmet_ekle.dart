import 'package:flutter/material.dart';
import '../services/api_service.dart';

class DoktorHizmetEkleEkrani extends StatefulWidget {
  final int doktorId;

  const DoktorHizmetEkleEkrani({Key? key, required this.doktorId})
    : super(key: key);

  @override
  _DoktorHizmetEkleEkraniState createState() => _DoktorHizmetEkleEkraniState();
}

class _DoktorHizmetEkleEkraniState extends State<DoktorHizmetEkleEkrani> {
  final _formKey = GlobalKey<FormState>();

  // Veriler
  List<dynamic> _tumHizmetler = []; // API'den gelen ham liste
  List<String> _kategoriler = []; // Ayrıştırılmış kategoriler
  List<dynamic> _filtrelenmisHizmetler = []; // Seçilen kategoriye ait hizmetler

  // Seçimler
  String? _secilenKategori;
  int? _secilenHizmetId;

  final TextEditingController _fiyatController = TextEditingController();
  final TextEditingController _aciklamaController = TextEditingController();

  bool _yukleniyor = true;
  bool _kaydediliyor = false;

  @override
  void initState() {
    super.initState();
    _hizmetListesiniGetir();
  }

  Future<void> _hizmetListesiniGetir() async {
    try {
      final data = await ApiService.get('/hizmetler');
      setState(() {
        _tumHizmetler = data['hizmetler'];

        // Kategorileri ayıkla
        _kategoriler = _tumHizmetler
            .map((e) => e['Kategori'].toString())
            .toSet()
            .toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Bağlantı Hatası.")));
    } finally {
      // BAŞARILI DA OLSA HATALI DA OLSA YÜKLEMEYİ DURDUR
      if (mounted) {
        setState(() {
          _yukleniyor = false;
        });
      }
    }
  }

  void _kategoriSecildi(String? yeniKategori) {
    setState(() {
      _secilenKategori = yeniKategori;
      _secilenHizmetId = null; // Kategori değişirse hizmet sıfırlanır

      _filtrelenmisHizmetler = _tumHizmetler
          .where((element) => element['Kategori'] == yeniKategori)
          .toList();
    });
  }

  Future<void> _kaydet() async {
    if (!_formKey.currentState!.validate() || _secilenHizmetId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Lütfen bir hizmet seçin.")));
      return;
    }

    setState(() {
      _kaydediliyor = true;
    });

    try {
      await ApiService.post('/doktor/hizmet_yonetimi', {
        'DoktorId': widget.doktorId,
        'HizmetId': _secilenHizmetId,
        'Fiyat': double.parse(_fiyatController.text),
        'Aciklama': _aciklamaController.text,
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Hizmet Eklendi! ✅")));
      Navigator.pop(context, true); // True dönerek listeyi yenilemesini söyle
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
        title: Text("Yeni Hizmet Ekle"),
        backgroundColor: Colors.teal,
      ),
      body: _yukleniyor
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Hizmet Detayları",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                    SizedBox(height: 20),

                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: "Hizmet Kategorisi",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category, color: Colors.teal),
                      ),
                      value: _secilenKategori,
                      items: _kategoriler.map((kat) {
                        return DropdownMenuItem(value: kat, child: Text(kat));
                      }).toList(),
                      onChanged: _kategoriSecildi,
                    ),
                    SizedBox(height: 15),

                    DropdownButtonFormField<int>(
                      decoration: InputDecoration(
                        labelText: "Hizmet Seçiniz",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(
                          Icons.medical_services,
                          color: Colors.teal,
                        ),
                        filled: _secilenKategori == null, // Pasifse gri yap
                      ),
                      value: _secilenHizmetId,
                      // Eğer kategori seçilmediyse liste boş, seçildiyse filtrelenmiş liste
                      items: _secilenKategori == null
                          ? []
                          : _filtrelenmisHizmetler.map((hizmet) {
                              return DropdownMenuItem<int>(
                                value: int.parse(hizmet['Id'].toString()),
                                child: Text(
                                  hizmet['Ad'],
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                      onChanged: _secilenKategori == null
                          ? null // Kategori yoksa tıklanamaz
                          : (val) => setState(() => _secilenHizmetId = val),
                    ),
                    SizedBox(height: 15),

                    TextFormField(
                      controller: _fiyatController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: "Hizmet Ücreti (TL)",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(
                          Icons.attach_money,
                          color: Colors.teal,
                        ),
                        suffixText: "TL",
                      ),
                      validator: (val) =>
                          val!.isEmpty ? "Ücret girmelisiniz" : null,
                    ),
                    SizedBox(height: 15),

                    TextFormField(
                      controller: _aciklamaController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: "Hizmet Açıklaması (Opsiyonel)",
                        hintText:
                            "Örn: Aşı karnesi hediyedir, Pfizer marka aşı kullanılır...",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.note, color: Colors.teal),
                      ),
                    ),
                    SizedBox(height: 25),

                    // KAYDET BUTONU
                    SizedBox(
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
                                "HİZMETİ LİSTEME EKLE",
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
