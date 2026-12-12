import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotimer/services/kento_promo.dart';
import 'package:gotimer/translate/translate.dart';
import 'package:gotimer/view/info_page.dart';
import 'package:gotimer/widgets/kento_promo_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Kento gösterim kuralı', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      KentoPromo.enabled = true;
      KentoPromo.pending.value = false;
    });

    test('her açılışta ve her oynanmış maçtan sonra (üst sınır yok)', () async {
      for (var i = 0; i < 20; i++) {
        expect(await KentoPromo.checkLaunch(), isTrue);
        await KentoPromo.recordPlayedGame();
        expect(KentoPromo.pending.value, isTrue);
        await KentoPromo.markShown();
        expect(KentoPromo.pending.value, isFalse);
      }
    });

    test('"Bugün gösterme" o gün susturur, ertesi gün yeniden gösterir',
        () async {
      final today = DateTime(2026, 12, 12, 9, 30);
      await withClock(Clock.fixed(today), () async {
        await KentoPromo.snoozeToday();
        expect(await KentoPromo.checkLaunch(), isFalse);
        await KentoPromo.recordPlayedGame();
        expect(KentoPromo.pending.value, isFalse);
      });
      // Aynı günün gece yarısına doğru hâlâ susturulmuş
      await withClock(Clock.fixed(DateTime(2026, 12, 12, 23, 59)), () async {
        expect(await KentoPromo.checkLaunch(), isFalse);
      });
      // Ertesi gün yeniden çıkar
      await withClock(Clock.fixed(DateTime(2026, 12, 13, 0, 1)), () async {
        expect(await KentoPromo.checkLaunch(), isTrue);
        await KentoPromo.recordPlayedGame();
        expect(KentoPromo.pending.value, isTrue);
      });
    });

    test('kapalıyken (testler/çekim) hiç gösterilmez', () async {
      KentoPromo.enabled = false;
      expect(await KentoPromo.checkLaunch(), isFalse);
      await KentoPromo.recordPlayedGame();
      expect(KentoPromo.pending.value, isFalse);
      KentoPromo.enabled = true;
    });

    test('bağlantılar brifteki gibi', () {
      expect(KentoPromo.iosUrl, contains('id6802888984'));
      expect(KentoPromo.iosUrl, contains('pt=129156395&ct=gotimer'));
      expect(KentoPromo.androidUrl, contains('id=com.borakececi.offlinebadukai'));
      expect(KentoPromo.androidUrl, contains('utm_campaign%3Dcrosspromo'));
    });
  });

  group('Kento arayüzü', () {
    testWidgets('bilgi ekranında Kento satırı var (her dilde metin dolu)',
        (tester) async {
      for (final lang in AppStrings.supportedLanguages) {
        for (final key in [
          'kentoPromoHeadline',
          'kentoStepCapture',
          'kentoStepSgf',
          'kentoStepAi',
          'kentoOffline',
          'kentoPromoFrom',
          'kentoPromoOpen',
          'kentoPromoLater',
          'kentoPromoToday',
          'kentoOtherApps',
          'kentoInfoLine',
        ]) {
          final v = AppStrings.t(lang, key);
          expect(v.isNotEmpty && v != key, isTrue, reason: '$lang/$key');
        }
      }

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: InfoButton(languageCode: 'en'))),
        ),
      );
      await tester.tap(find.byType(InfoButton));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('kento_info_row')), findsOneWidget);
      expect(find.text('Kento'), findsOneWidget);
      expect(find.text('My other apps'.toUpperCase()), findsOneWidget);
    });

    testWidgets('dialog açılır, "Bugün gösterme" bugünün tarihini kaydeder',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showKentoPromoDialog(context, 'tr'),
              child: const Text('aç'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('aç'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('kento_promo_dialog')), findsOneWidget);
      expect(find.text('Maçını Kento ile kaydet!'), findsOneWidget);
      expect(find.byKey(const ValueKey('kento_promo_offline')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('kento_promo_today')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('kento_promo_dialog')), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString('kento_promo_snoozed_day'),
        KentoPromo.dayKey(DateTime.now()),
      );
      expect(prefs.getInt('kento_promo_shows'), 1);
    });

    testWidgets('sağ üst çarpı dialogu kapatır, ertelemez', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showKentoPromoDialog(context, 'tr'),
              child: const Text('aç'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('aç'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('kento_promo_close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('kento_promo_dialog')), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('kento_promo_snoozed_day'), isNull);
    });
  });
}
