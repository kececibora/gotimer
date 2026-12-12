import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:gotimer/services/kento_promo.dart';
import 'package:gotimer/main.dart';
import 'package:gotimer/view/info_page.dart';
import 'package:gotimer/widgets/change_lang_widgets.dart';
import 'package:gotimer/widgets/kento_promo_widgets.dart';

// Gerçek cihaz/simülatörde duman testi: açılış, bilgi ekranındaki Kento
// satırı, Kento dialogu ve mağaza bağlantısının uygulama dışında açılması.
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/kento_smoke_test.dart -d <udid>
// Bağlantıya dokununca "SMOKE_TAPPED" yazılır; uygulama arka plana düşer.
// Dışarıdan (xcrun simctl launch) öne getirilince test biter.
class _Lifecycle with WidgetsBindingObserver {
  final states = <AppLifecycleState>[];
  final resumed = Completer<void>();
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    states.add(state);
    if (state == AppLifecycleState.resumed && !resumed.isCompleted) {
      resumed.complete();
    }
  }
}

void main() {
  // Kento dialogu her açılışta çıkar; testleri/çekimleri bozmasın.
  KentoPromo.enabled = false;
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

  testWidgets('kento smoke', (tester) async {
    AppLanguage.set('tr');
    await tester.pumpWidget(const GoTimerApp());
    await tester.pumpAndSettle();
    debugPrint('SMOKE_LAUNCHED');
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();

    // Bilgi ekranı
    await tester.tap(find.byType(InfoButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('kento_info_row')), findsOneWidget);
    await wait(400);
    await binding.takeScreenshot('smoke/info');
    debugPrint('SMOKE_INFO_OK');

    // Dialog görünümü (gösterim kuralını beklemeden doğrudan açılır)
    final ctx = tester.element(find.byKey(const ValueKey('kento_info_row')));
    unawaited(showKentoPromoDialog(ctx, 'tr'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('kento_promo_dialog')), findsOneWidget);
    await wait(400);
    await binding.takeScreenshot('smoke/dialog');
    await tester.tap(find.byKey(const ValueKey('kento_promo_later')));
    await tester.pumpAndSettle();
    debugPrint('SMOKE_DIALOG_OK');

    // Mağaza bağlantısı: uygulama dışında açılmalı (uygulama arka plana düşer)
    final life = _Lifecycle();
    WidgetsBinding.instance.addObserver(life);
    await tester.tap(find.byKey(const ValueKey('kento_info_row')));
    await tester.pump();
    debugPrint('SMOKE_TAPPED');
    await life.resumed.future.timeout(
      const Duration(seconds: 60),
      onTimeout: () {},
    );
    WidgetsBinding.instance.removeObserver(life);
    debugPrint('SMOKE_LIFECYCLE ${life.states.map((s) => s.name).join(",")}');
    expect(
      life.states.any(
        (s) => s == AppLifecycleState.inactive || s == AppLifecycleState.paused,
      ),
      isTrue,
      reason: 'Bağlantı uygulama dışında açılmadı',
    );
  });
}
