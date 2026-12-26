import 'package:flutter/material.dart';

class OzetOnayEkrani extends StatelessWidget {
  final Map<String, dynamic> doktor;
  final List<dynamic> secilenHizmetler;
  final double tahminiTutar;
  final Map<String, dynamic> hastaBilgileri;

  const OzetOnayEkrani({
    Key? key,
    required this.doktor,
    required this.secilenHizmetler,
    required this.tahminiTutar,
    required this.hastaBilgileri,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Sipariş Özeti"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BAŞLIK
            Text(
              "Kontrol Et ve Onayla",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.teal,
              ),
            ),
            SizedBox(height: 20),

            // DOKTOR BİLGİSİ
            Card(
              child: ListTile(
                leading: Icon(Icons.person, color: Colors.teal),
                title: Text("${doktor['Ad']} ${doktor['Soyad']}"),
                subtitle: Text(
                  "Uzmanlık: ${doktor['UzmanlikAlani'] ?? 'Veteriner'}",
                ),
              ),
            ),
            SizedBox(height: 10),

            // SEÇİLEN HİZMETLER LİSTESİ
            Text(
              "Seçilen Hizmetler:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: secilenHizmetler.length,
                itemBuilder: (context, index) {
                  final hizmet = secilenHizmetler[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text("- ${hizmet['HizmetAdi']}"),
                    trailing: Text("${hizmet['Fiyat']} TL"),
                  );
                },
              ),
            ),
            Divider(thickness: 2),

            // FİYAT HESAPLAMASI
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Açılış Ücreti:"),
                Text("${doktor['AcilisUcreti']} TL"),
              ],
            ),
            SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Hizmetler Toplamı:"),
                Text(
                  "${tahminiTutar - double.parse(doktor['AcilisUcreti'].toString())} TL",
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "TOPLAM TAHMİNİ:",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.teal,
                  ),
                ),
                Text(
                  "$tahminiTutar TL",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.teal,
                  ),
                ),
              ],
            ),

            SizedBox(height: 20),

            // SİPARİŞİ TAMAMLA BUTONU
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // BURAYA TALEP GÖNDERME KODU GELECEK
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Talep Gönderme Henüz Aktif Değil")),
                  );
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                child: Text(
                  "HEKİMİ ÇAĞIR (TALEP GÖNDER)",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
