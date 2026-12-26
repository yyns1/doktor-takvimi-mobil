import 'package:flutter/material.dart';

import 'package:table_calendar/table_calendar.dart'; // Takvim paketi
import 'package:intl/intl.dart'; // Tarih formatlama için (YYYY-MM-DD)
import '../services/api_service.dart';

class RandevuSecimSayfasi extends StatefulWidget {
  final Map<String, dynamic> doktor;
  final Map<String, dynamic> hastaBilgileri;

  const RandevuSecimSayfasi({
    Key? key,
    required this.doktor,
    required this.hastaBilgileri,
  }) : super(key: key);

  @override
  _RandevuSecimSayfasiState createState() => _RandevuSecimSayfasiState();
}

class _RandevuSecimSayfasiState extends State<RandevuSecimSayfasi> {
  // --- STATE (HAFIZA) DEĞİŞKENLERİ ---

  // Takvim için
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  // Slot listesi için
  bool _yukleniyor = true;
  List<dynamic> _gununSlotlari = [];
  String _hataMesaji = '';

  late int _doktorId;

  // --- FONKSİYONLAR ---

  @override
  void initState() {
    super.initState();
    _doktorId = int.parse(widget.doktor['Id'].toString());

    _slotlariGetir(_selectedDay);
  }

  Future<void> _slotlariGetir(DateTime tarih) async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = '';
      _gununSlotlari = [];
    });

    try {
      final String formatliTarih = DateFormat('yyyy-MM-dd').format(tarih);

      final data = await ApiService.get('/doktorlar/musait_saatler', queryParams: {
        'doktorId': _doktorId.toString(),
        'tarih': formatliTarih,
      });

      setState(() {
        _gununSlotlari = data is List ? data : [];
        _yukleniyor = false;
      });
    } catch (e) {
      setState(() {
        _hataMesaji = 'Sunucuya bağlanılamadı: $e';
        _yukleniyor = false;
      });
    }
  }

  Future<void> _randevuAl(int slotId, int hastaId) async {
    setState(() {
      _yukleniyor = true;
    });

    try {
      final responseData = await ApiService.post('/randevular/al', {
        'slotId': slotId,
        'hastaId': hastaId,
      });

      _mesajGoster(context, responseData['mesaj'], Colors.green);
      _slotlariGetir(_selectedDay);
    } catch (e) {
      _mesajGoster(context, 'Hata: $e', Colors.red);
    }
  }

  void _mesajGoster(BuildContext context, String mesaj, Color renk) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mesaj), backgroundColor: renk));
  }

  void _slotSecildi(Map<String, dynamic> slot) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Randevu Onayı'),
        content: Text(
          'Saat ${slot['saat']} için randevu almak istediğinize emin misiniz?',
        ),
        actions: [
          TextButton(
            child: Text('İptal'),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          ElevatedButton(
            child: Text('Onayla'),
            onPressed: () {
              final int hastaId = int.parse(
                widget.hastaBilgileri['Id'].toString(),
              );
              final int slotId = int.parse(slot['slotId']);
              _randevuAl(slotId, hastaId);
              Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  // --- ARAYÜZ (build) ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dr. ${widget.doktor['AdSoyad'] ?? ''}"),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(20.0),
          child: Text(
            widget.doktor['UzmanlikAlani'] ?? 'Randevu Takvimi',
            style: TextStyle(fontSize: 16.0, color: Colors.white70),
          ),
        ),
      ),

      body: Column(
        children: [
          // AYLIK TAKVİM (Doktor panelindekiyle aynı)
          TableCalendar(
            locale: 'tr_TR',
            firstDay: DateTime.now(), // Geçmiş günleri seçtirme
            lastDay: DateTime.now().add(Duration(days: 90)), // 3 ay sonrası
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            calendarFormat: CalendarFormat.week, // Haftalık görünüm

            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
              _slotlariGetir(selectedDay);
            },
          ),

          Divider(thickness: 1),

          // SEÇİLİ GÜNÜN SLOT LİSTESİ (Hasta için olan)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              '${DateFormat.yMMMMd('tr_TR').format(_selectedDay)} Günü Müsait Saatler',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          Expanded(child: _buildSlotGrid()),
        ],
      ),
    );
  }

  Widget _buildSlotGrid() {
    if (_yukleniyor) {
      return Center(child: CircularProgressIndicator());
    }

    if (_hataMesaji.isNotEmpty) {
      return Center(
        child: Text(_hataMesaji, style: TextStyle(color: Colors.red)),
      );
    }

    if (_gununSlotlari.isEmpty) {
      return Center(
        child: Text('Bu tarih için hiç müsait saat bulunmamaktadır.'),
      );
    }

    // API'den gelen slotları kutucuklar halinde listele
    return GridView.builder(
      padding: EdgeInsets.all(16),
      // 3 sütunlu bir grid
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.5, // Kutucukların en-boy oranı
      ),
      itemCount: _gununSlotlari.length,
      itemBuilder: (context, index) {
        final slot = _gununSlotlari[index];
        final bool doluMu = slot['doluMu'];

        return ElevatedButton(
          onPressed: doluMu
              ? null
              : () {
                  _slotSecildi(slot);
                },

          style: ElevatedButton.styleFrom(
            backgroundColor: doluMu ? Colors.grey[300] : Colors.blue,
            disabledBackgroundColor: Colors.grey[300],
          ),

          child: Text(
            slot['saat'],
            style: TextStyle(
              color: doluMu ? Colors.grey[600] : Colors.white,
              decoration: doluMu ? TextDecoration.lineThrough : null,
            ),
          ),
        );
      },
    );
  }
}
