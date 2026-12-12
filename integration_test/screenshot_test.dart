import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:gotimer/services/kento_promo.dart';
import 'package:gotimer/main.dart';
import 'package:gotimer/translate/translate.dart';
import 'package:gotimer/widgets/change_lang_widgets.dart';

// Mağaza ekran görüntülerini (ham, yazısız) tüm dillerde tek seferde üretir.
// Çalıştırma (telefon ve iPad için ayrı ayrı):
//   flutter drive \
//     --driver=test_driver/integration_test.dart \
//     --target=integration_test/screenshot_test.dart \
//     -d <ios-simulator-udid> [--dart-define=SCREENSHOT_PREFIX=ipad_] \
//     [--dart-define=SCREENSHOT_LANGS=en,tr]
// Görseller store_screenshots/<dil>/<önek><ad>.png olarak yazılır (gitignore'lu).
// Başlık bantları ve mağaza boyutları .agent/make_store_screenshots.py ile eklenir.
void main() {
  // Kento dialogu her açılışta çıkar; testleri/çekimleri bozmasın.
  KentoPromo.enabled = false;
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Saat ve silikleşme animasyonu gerçek zamanlı aksın (varsayılan politika
  // yalnız pump() ile kare çizer).
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  const prefix = String.fromEnvironment('SCREENSHOT_PREFIX');
  const langsArg = String.fromEnvironment('SCREENSHOT_LANGS');
  final langs = langsArg.isEmpty
      ? AppStrings.supportedLanguages
      : langsArg.split(',');

  // Önceki ekranı (ve çalışan saatini) tamamen sök.
  Future<void> teardown(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
  }

  Future<void> shot(String lang, String name) =>
      binding.takeScreenshot('$lang/$prefix$name');

  // TimerScreen'i açıp başlatır (aktif oyuncu vurgulu). [wait] kadar gerçek
  // süre akıtılır (az süre uyarısını göstermek için).
  Future<void> startTimer(
    WidgetTester tester,
    Widget timer, {
    Duration wait = Duration.zero,
  }) async {
    await teardown(tester);
    await tester.pumpWidget(
      MaterialApp(debugShowCheckedModeBanner: false, home: timer),
    );
    await tester.pumpAndSettle();
    // Çalışan saatte periyodik zamanlayıcı var: pumpAndSettle KULLANILMAZ.
    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pump();
    if (wait > Duration.zero) await Future<void>.delayed(wait);
    // Canlı modda pump(süre) gerçek zamanı beklemez; silikleşme animasyonu
    // için gerçekten bekle.
    await Future<void>.delayed(const Duration(milliseconds: 450));
    await tester.pump();
  }

  testWidgets('store screenshots', (tester) async {
    var surfaceConverted = false;

    for (final lang in langs) {
      AppLanguage.set(lang);

      // 1) Ana ekran (zaman sistemi seçimi)
      await teardown(tester);
      await tester.pumpWidget(const GoTimerApp());
      await tester.pumpAndSettle();
      if (!surfaceConverted) {
        await binding.convertFlutterSurfaceToImage();
        await tester.pumpAndSettle();
        surfaceConverted = true;
      }
      await shot(lang, '01_home');

      // 2) Byoyomi ayarları + hazır ayarlar (ilki seçili)
      final byoyomiBtn = find.byIcon(Icons.hourglass_bottom_rounded);
      await tester.ensureVisible(byoyomiBtn);
      await tester.pumpAndSettle();
      await tester.tap(byoyomiBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('preset_0')));
      await tester.pumpAndSettle();
      await shot(lang, '02_settings');

      // 3) Japon byoyomi — maç ortası
      await startTimer(
        tester,
        const TimerScreen(
          timeSystem: TimeSystemIds.byoyomi,
          blackMainTime: 0,
          whiteMainTime: 1234,
          blackByoyomi: 30,
          whiteByoyomi: 30,
          blackByoyomiCount: 3,
          whiteByoyomiCount: 3,
        ),
      );
      await shot(lang, '03_byoyomi_running');

      // 4) Az süre uyarısı — siyah son hakta, 00:07 (kırmızı)
      await startTimer(
        tester,
        const TimerScreen(
          timeSystem: TimeSystemIds.byoyomi,
          blackMainTime: 0,
          whiteMainTime: 754,
          blackByoyomi: 30,
          whiteByoyomi: 30,
          blackByoyomiCount: 1,
          whiteByoyomiCount: 5,
        ),
        wait: const Duration(milliseconds: 23300),
      );
      await shot(lang, '04_low_time');

      // 5) Kanada byoyomi
      await startTimer(
        tester,
        const TimerScreen(
          timeSystem: TimeSystemIds.canada,
          blackMainTime: 0,
          whiteMainTime: 1500,
          blackByoyomi: 300,
          whiteByoyomi: 300,
          blackByoyomiCount: 25,
          whiteByoyomiCount: 25,
        ),
      );
      await shot(lang, '05_canada_running');

      // 6) Fischer (artış bilgisi görünür)
      await startTimer(
        tester,
        const TimerScreen(
          timeSystem: TimeSystemIds.fischer,
          blackMainTime: 305,
          whiteMainTime: 612,
          blackByoyomi: 5,
          whiteByoyomi: 5,
          blackByoyomiCount: 0,
          whiteByoyomiCount: 0,
        ),
      );
      await shot(lang, '06_fischer_running');
    }

    // Son ekranın saatini durdur (bekleyen zamanlayıcı hatasını önler).
    await teardown(tester);
  });
}
