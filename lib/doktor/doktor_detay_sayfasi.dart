import 'package:flutter/material.dart';
import '../hasta/randevu_secim_sayfasi.dart';

class DoktorDetaySayfasi extends StatelessWidget {
  // Doktor verisini Map olarak alıyoruz (Arama sonucundan gelen)
  final Map<String, dynamic> doktor;
  final Map<String, dynamic> hastaBilgileri;
  const DoktorDetaySayfasi({
    Key? key,
    required this.doktor,
    required this.hastaBilgileri,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Doktor Profili')),

      // body: ListView, ekranın taşması durumunda (uzun 'Hakkında' yazıları)
      // kaydırılabilir (scroll) olmasını sağlar.
      body: ListView(
        padding: EdgeInsets.all(16.0), // Her yerden 16 piksel boşluk
        children: [
          // --- 1. Üst Kısım: Fotoğraf (Yer Tutucu) ve İsim ---
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                // Fotoğraf yerine şimdilik
                radius: 50,
                backgroundColor: Colors.blue.shade100,
                child: Icon(
                  Icons.person,
                  size: 60,
                  color: Colors.blue.shade800,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                // Yazıların taşmasını engeller
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doktor['AdSoyad'] ?? 'Doktor Adı',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      doktor['UzmanlikAlani'] ?? 'Uzmanlık',
                      style: TextStyle(fontSize: 18, color: Colors.grey[700]),
                    ),
                    SizedBox(height: 4),
                    Text(
                      doktor['Sehir'] ?? 'Şehir',
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 24),
          Divider(), // Ayırıcı çizgi
          // --- 2. Kısım: Hakkında ---
          Text(
            'Hakkında',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            doktor['Hakkinda'] ?? 'Doktor hakkında bilgi bulunamadı.',
            style: TextStyle(fontSize: 16, height: 1.5), // Satır yüksekliği
          ),

          SizedBox(height: 24),
          Divider(),

          // --- 3. Kısım: İletişim Bilgileri (O resimdeki gibi) ---
          Text(
            'İletişim & Adres',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          ListTile(
            leading: Icon(Icons.phone, color: Colors.blue),
            title: Text(doktor['Telefon'] ?? 'Telefon bilgisi yok'),
          ),
          ListTile(
            leading: Icon(Icons.email, color: Colors.blue),
            title: Text(doktor['Email'] ?? 'E-posta bilgisi yok'),
          ),
          ListTile(
            leading: Icon(Icons.location_on, color: Colors.blue),
            // TODO: Veritabanına 'Adres' diye ayrı bir kolon eklememiz daha iyi olur.
            // Şimdilik 'Hakkinda' alanını adres varsayıyoruz.
            title: Text(doktor['Adres'] ?? 'Adres bilgisi bulunamadı.'),
          ),
          SizedBox(height: 80), // Alttaki buton için boşluk
        ],
      ),

      // --- 4. Kısım: Altta Sabit "Randevu Al" Butonu ---
      // bottomNavigationBar, butonun klavye açılsa bile altta sabit kalmasını sağlar
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: () {
            // TODO: BURASI BİZİ AŞAMA 2'YE (O karmaşık "saat seçme" ekranına) GÖTÜRECEK
            Navigator.push(
              context,
              MaterialPageRoute(
                // Yeni sayfayı oluştur ve 'doktor' verisini ona yolla
                builder: (context) => RandevuSecimSayfasi(
                  doktor: doktor,

                  // YENİ EKLEDİĞİMİZ SATIR:
                  hastaBilgileri: hastaBilgileri,
                ),
              ),
            );
            // Navigator.push(context, MaterialPageRoute(builder: ...));
          },
          child: Text('Randevu Al'),
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 16),
            textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
