import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// Aynı geliştiricinin diğer uygulaması Kento'ya bağlantı.
///
/// Dialog iki anda gösterilir (üst sınır yok):
/// - uygulama her açıldığında (soğuk başlatma; arka plandan dönüşte değil),
/// - oynanmış bir maçtan (en az [minMoves] hamle ya da [minPlayed] süre)
///   ana ekrana dönülünce.
/// "Bugün gösterme" seçilirse o günün geri kalanında gösterilmez, ertesi
/// gün yeniden başlar. Kayıtlar yalnızca cihazda tutulur; reklam ağı ya da
/// izleme yok.
class KentoPromo {
  KentoPromo._();

  static const iosUrl =
      'https://apps.apple.com/app/apple-store/id6802888984?pt=129156395&ct=gotimer&mt=8';
  static const androidUrl =
      'https://play.google.com/store/apps/details?id=com.borakececi.offlinebadukai&referrer=utm_source%3Dgotimer%26utm_medium%3Dapp%26utm_campaign%3Dcrosspromo';
  static const iconAsset = 'assets/promo/kento_icon.png';

  static const minMoves = 20;
  static const minPlayed = Duration(minutes: 10);

  static const _kShows = 'kento_promo_shows';
  static const _kSnoozedDay = 'kento_promo_snoozed_day';

  /// Otomatik gösterimi kapatır (testler, mağaza görüntüsü çekimi).
  /// Bilgi ekranındaki satır her zaman görünür.
  static bool enabled = true;

  /// Maç sonu dialogu bekliyor; ana ekran göründüğünde açılır.
  static final ValueNotifier<bool> pending = ValueNotifier<bool>(false);

  /// Ana ekranın tekrar göründüğünü (üstündeki ekranın kapandığını) bildirir.
  static final RouteObserver<ModalRoute<void>> routeObserver =
      RouteObserver<ModalRoute<void>>();

  static String get storeUrl =>
      defaultTargetPlatform == TargetPlatform.iOS ? iosUrl : androidUrl;

  static Future<void> openStore() async {
    try {
      await launchUrl(Uri.parse(storeUrl), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  /// Yerel takvim günü, ör. "2026-12-12".
  static String dayKey(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-'
      '${t.month.toString().padLeft(2, '0')}-'
      '${t.day.toString().padLeft(2, '0')}';

  /// Gösterim kuralı: bugün "Bugün gösterme" seçilmediyse her zaman.
  static bool shouldShow({required String? snoozedDay, required DateTime now}) =>
      snoozedDay != dayKey(now);

  static Future<bool> _allowed() async {
    if (!enabled) return false;
    try {
      final p = await SharedPreferences.getInstance();
      return shouldShow(
        snoozedDay: p.getString(_kSnoozedDay),
        now: clock.now(),
      );
    } catch (_) {
      return false;
    }
  }

  /// Ana ekran ilk kurulduğunda çağrılır.
  static Future<bool> checkLaunch() => _allowed();

  /// Bir maç eşiği geçince (oturum başına bir kez) çağrılır.
  static Future<void> recordPlayedGame() async {
    if (await _allowed()) pending.value = true;
  }

  static Future<void> markShown() async {
    pending.value = false;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setInt(_kShows, (p.getInt(_kShows) ?? 0) + 1);
    } catch (_) {}
  }

  /// Bugünün geri kalanında gösterme; yarın yeniden başlar.
  static Future<void> snoozeToday() async {
    pending.value = false;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kSnoozedDay, dayKey(clock.now()));
    } catch (_) {}
  }
}
