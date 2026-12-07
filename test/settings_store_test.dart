import 'package:flutter_test/flutter_test.dart';
import 'package:gotimer/services/timer_settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Hazır ayar etiketleri', () {
    String en(TimerPreset p, String sys) =>
        p.label(sys, h: 'h', m: 'm', s: 's');

    test('Japon byoyomi / Kanada / Fischer / Basit', () {
      expect(en(const TimerPreset(600, 30, 3), 'byoyomi'), '10m + 3×30s');
      expect(en(const TimerPreset(600, 300, 25), 'canada'), '10m + 25/5m');
      expect(en(const TimerPreset(300, 5), 'fischer'), '5m + 5s');
      expect(en(const TimerPreset(3600), 'simple'), '1h');
      expect(en(const TimerPreset(5400), 'simple'), '1h 30m');
    });

    test('Çok harfli birimlerde boşluk, tek karakterlide bitişik', () {
      expect(
        const TimerPreset(
          600,
          30,
          3,
        ).label('byoyomi', h: 'sa', m: 'dk', s: 'sn'),
        '10 dk + 3×30 sn',
      );
      expect(
        const TimerPreset(600, 30, 3).label('byoyomi', h: '時間', m: '分', s: '秒'),
        '10分 + 3×30秒',
      );
    });

    test('Her sistemde en az bir hazır ayar var', () {
      for (final sys in ['byoyomi', 'canada', 'simple', 'fischer']) {
        expect(TimerPreset.bySystem[sys], isNotEmpty, reason: sys);
      }
    });
  });

  group('Son ayarlar deposu', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('Kaydedilen ayar geri okunur, sistemler birbirine karışmaz', () async {
      const s = SavedTimerSettings(
        useDifferent: true,
        black: PlayerTimeSetting(mainSec: 1200, byoSec: 30, count: 5),
        white: PlayerTimeSetting(mainSec: 600, byoSec: 20, count: 3),
      );
      await TimerSettingsStore.save('byoyomi', s);

      final back = await TimerSettingsStore.load('byoyomi');
      expect(back, isNotNull);
      expect(back!.useDifferent, isTrue);
      expect(back.black.mainSec, 1200);
      expect(back.white.byoSec, 20);
      expect(back.white.count, 3);

      expect(await TimerSettingsStore.load('canada'), isNull);
    });

    test('Bozuk kayıt varsayılana düşer (çökmez)', () async {
      SharedPreferences.setMockInitialValues({
        'last_settings_byoyomi': '{bozuk json',
        'last_settings_canada':
            '{"different": true, "black": [1,2], "white": [1,2,3]}',
        'last_settings_simple':
            '{"different": false, "black": [-5,0,0], "white": [1,0,0]}',
      });
      expect(await TimerSettingsStore.load('byoyomi'), isNull);
      expect(await TimerSettingsStore.load('canada'), isNull);
      expect(await TimerSettingsStore.load('simple'), isNull);
    });
  });
}
