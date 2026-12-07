import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Bir oyuncunun süre ayarı (saniye cinsinden).
class PlayerTimeSetting {
  final int mainSec;
  final int byoSec; // byoyomi / Kanada blok süresi / Fischer artışı
  final int count; // Japon hak sayısı / Kanada hamle sayısı

  const PlayerTimeSetting({
    required this.mainSec,
    required this.byoSec,
    required this.count,
  });

  List<int> toJson() => [mainSec, byoSec, count];

  static PlayerTimeSetting? fromJson(Object? json) {
    if (json is! List || json.length != 3) return null;
    if (json.any((e) => e is! int || e < 0)) return null;
    return PlayerTimeSetting(
      mainSec: json[0] as int,
      byoSec: json[1] as int,
      count: json[2] as int,
    );
  }
}

/// Bir zaman sistemi için son kullanılan ayarlar.
class SavedTimerSettings {
  final bool useDifferent;
  final PlayerTimeSetting black;
  final PlayerTimeSetting white;

  const SavedTimerSettings({
    required this.useDifferent,
    required this.black,
    required this.white,
  });

  Map<String, Object> toJson() => {
    'v': 1,
    'different': useDifferent,
    'black': black.toJson(),
    'white': white.toJson(),
  };

  static SavedTimerSettings? fromJson(Object? json) {
    if (json is! Map) return null;
    final black = PlayerTimeSetting.fromJson(json['black']);
    final white = PlayerTimeSetting.fromJson(json['white']);
    final different = json['different'];
    if (black == null || white == null || different is! bool) return null;
    return SavedTimerSettings(
      useDifferent: different,
      black: black,
      white: white,
    );
  }
}

/// Her zaman sistemi için son ayarları cihazda saklar. Kayıt bozuksa ya da
/// eklenti yoksa (test, masaüstü) sessizce varsayılanlara düşülür.
class TimerSettingsStore {
  TimerSettingsStore._();

  static String _key(String timeSystem) => 'last_settings_$timeSystem';

  static Future<SavedTimerSettings?> load(String timeSystem) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key(timeSystem));
      if (raw == null) return null;
      return SavedTimerSettings.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(String timeSystem, SavedTimerSettings s) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key(timeSystem), jsonEncode(s.toJson()));
    } catch (_) {}
  }
}

/// Tek dokunuşla seçilen hazır ayar (iki oyuncu için aynı).
class TimerPreset {
  final int mainSec;
  final int byoSec;
  final int count;

  const TimerPreset(this.mainSec, [this.byoSec = 0, this.count = 0]);

  /// Yaygın kulüp/turnuva ayarları.
  static const Map<String, List<TimerPreset>> bySystem = {
    'byoyomi': [
      TimerPreset(600, 30, 3),
      TimerPreset(1800, 30, 5),
      TimerPreset(3600, 30, 5),
    ],
    'canada': [
      TimerPreset(600, 300, 25),
      TimerPreset(1800, 300, 20),
      TimerPreset(3600, 300, 15),
    ],
    'simple': [
      TimerPreset(300),
      TimerPreset(900),
      TimerPreset(1800),
      TimerPreset(3600),
    ],
    'fischer': [
      TimerPreset(300, 5),
      TimerPreset(600, 10),
      TimerPreset(1800, 20),
    ],
  };

  /// "10m + 3×30s", "10m + 25/5m", "5m + 5s", "1h" gibi kısa etiket.
  /// Birimler dilin kendi kısaltmalarıyla gelir (sa/dk/sn, 分/秒 …).
  String label(
    String timeSystem, {
    required String h,
    required String m,
    required String s,
  }) {
    final main = formatShort(mainSec, h: h, m: m, s: s);
    switch (timeSystem) {
      case 'byoyomi':
        return '$main + $count×${formatShort(byoSec, h: h, m: m, s: s)}';
      case 'canada':
        return '$main + $count/${formatShort(byoSec, h: h, m: m, s: s)}';
      case 'fischer':
        return '$main + ${formatShort(byoSec, h: h, m: m, s: s)}';
      default:
        return main;
    }
  }

  static String formatShort(
    int sec, {
    required String h,
    required String m,
    required String s,
  }) {
    String part(int v, String unit) =>
        unit.length == 1 ? '$v$unit' : '$v $unit';
    final hh = sec ~/ 3600;
    final mm = (sec % 3600) ~/ 60;
    final ss = sec % 60;
    final parts = <String>[
      if (hh > 0) part(hh, h),
      if (mm > 0) part(mm, m),
      if (ss > 0 || sec == 0) part(ss, s),
    ];
    return parts.join(' ');
  }
}
