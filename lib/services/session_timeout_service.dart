// services/session_timeout_service.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'auth_service.dart';
import '../auth/giris_secim_ekrani.dart';

class SessionTimeoutService {
  static Timer? _timer;

  // 15 dakika timeout kontrolünü başlat
  static void start(BuildContext context) {
    _timer?.cancel();

    // Her 30 saniyede bir kontrol et (15 dakika dolmuş mu?)
    _timer = Timer.periodic(Duration(seconds: 30), (timer) async {
      if (!context.mounted) {
        stop();
        return;
      }

      final isValid = await AuthService.isSessionValid();

      if (!isValid) {
        // 15 dakika geçmiş, çıkış yap
        await AuthService.logout();

        // Tüm ekranları temizle ve login ekranına yönlendir
        if (context.mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => GirisSecimEkrani()),
            (route) => false,
          );

          // Kullanıcıya bilgi ver
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('15 dakika inaktif kaldığınız için çıkış yapıldı.'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 4),
            ),
          );
        }

        stop();
      }
    });
  }

  // Kontrolü durdur
  static void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
