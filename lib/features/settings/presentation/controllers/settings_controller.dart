import 'package:flutter/foundation.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/core/constants/app_constants.dart';
import 'package:noor/core/constants/prayer_coordinates.dart';
import 'package:noor/core/constants/prayer_locations.dart';
import 'package:noor/core/notifications/muezzin.dart';
import 'package:noor/core/storage/local_store.dart';

/// وضع المظهر: يتبع النظام أو يُثبَّت فاتحًا أو داكنًا.
enum AppAppearance { system, light, dark }

/// إعدادات المستخدم: المدينة، طريقة الحساب، مذهب العصر، ومظهر التطبيق.
/// كل شيء محفوظ محليًا، ولا يحتاج حسابًا.
class SettingsController extends ChangeNotifier {
  SettingsController(this._store) {
    _restore();
  }

  final LocalStore _store;

  PrayerLocation _location = kPrayerLocations.first;
  CalculationMethod _method = kCalculationMethods.first;
  bool _adhanEnabled = true;
  AppAppearance _appearance = AppAppearance.system;
  AppAccent _accent = AppAccent.gold;
  bool _amoled = false;
  bool _asrHanafi = false;
  bool _useLocation = false;
  Muezzin _muezzin = Muezzin.adhan1;
  bool _salawatEnabled = false;
  int _salawatMinutes = 30;
  int _hijriOffset = 0;
  double? _latitude;
  bool _exactAlarmsAllowed = true;
  double? _longitude;

  PrayerLocation get location => _location;
  CalculationMethod get method => _method;
  bool get adhanEnabled => _adhanEnabled;
  AppAppearance get appearance => _appearance;
  AppAccent get accent => _accent;
  bool get amoled => _amoled;
  bool get asrHanafi => _asrHanafi;
  bool get useLocation => _useLocation;
  Muezzin get muezzin => _muezzin;
  bool get salawatEnabled => _salawatEnabled;
  int get salawatMinutes => _salawatMinutes;

  /// تعديل التاريخ الهجري يدويًا: -١ أو ٠ أو +١ يوم.
  int get hijriOffset => _hijriOffset;

  /// هل يسمح أندرويد بجدولة إشعارات دقيقة؟ يضبطه رابط الإشعارات عند كل مزامنة.
  bool get exactAlarmsAllowed => _exactAlarmsAllowed;

  void setExactAlarmsAllowed(bool allowed) {
    if (_exactAlarmsAllowed == allowed) {
      return;
    }
    _exactAlarmsAllowed = allowed;
    notifyListeners();
  }

  /// إحداثيات الجهاز حين اختار المستخدم «استخدم موقعي».
  double? get latitude => _latitude;
  double? get longitude => _longitude;

  /// إحداثيات صالحة للاستخدام، أو null.
  PrayerCoordinates? get coordinates {
    final double? lat = _latitude;
    final double? lng = _longitude;
    if (lat == null || lng == null) {
      return null;
    }
    return PrayerCoordinates(latitude: lat, longitude: lng);
  }

  /// مذهب العصر في خدمة Aladhan: 0 الجمهور، 1 الحنفي.
  int get asrSchool => _asrHanafi ? 1 : 0;

  void _restore() {
    final String? cityId = _store.readString(AppConstants.keyCityId);
    if (cityId != null) {
      _location = kPrayerLocations.firstWhere(
        (PrayerLocation item) => item.id == cityId,
        orElse: () => kPrayerLocations.first,
      );
    }

    final int methodId =
        _store.readInt(AppConstants.keyMethodId, fallback: _method.id);
    _method = kCalculationMethods.firstWhere(
      (CalculationMethod item) => item.id == methodId,
      orElse: () => kCalculationMethods.first,
    );

    _muezzin = Muezzin.fromId(_store.readString(AppConstants.keyMuezzin));
    _salawatEnabled = _store.readBool(AppConstants.keySalawatEnabled);
    _salawatMinutes =
        _store.readInt(AppConstants.keySalawatMinutes, fallback: 30);

    _adhanEnabled = _store.readBool(
      AppConstants.keyAdhanEnabled,
      fallback: true,
    );

    _appearance = AppAppearance.values.firstWhere(
      (AppAppearance item) =>
          item.name == _store.readString(AppConstants.keyAppearance),
      orElse: () => AppAppearance.system,
    );
    _accent = AppAccentInfo.fromId(_store.readString(AppConstants.keyAccent));
    _amoled = _store.readBool(AppConstants.keyAmoled);
    _asrHanafi = _store.readBool(AppConstants.keyAsrHanafi);
    _useLocation = _store.readBool(AppConstants.keyUseLocation);
    _hijriOffset = _store.readInt(AppConstants.keyHijriOffset);
    if (_store.readBool(AppConstants.keyHasCoordinates)) {
      _latitude = _store.readDouble(AppConstants.keyLatitude);
      _longitude = _store.readDouble(AppConstants.keyLongitude);
    }
  }

  Future<void> setLocation(PrayerLocation location) async {
    if (location.id == _location.id) {
      return;
    }
    _location = location;
    notifyListeners();
    await _store.writeString(AppConstants.keyCityId, location.id);
  }

  Future<void> setMethod(CalculationMethod method) async {
    if (method.id == _method.id) {
      return;
    }
    _method = method;
    notifyListeners();
    await _store.writeInt(AppConstants.keyMethodId, method.id);
  }

  Future<void> setAdhanEnabled({required bool enabled}) async {
    _adhanEnabled = enabled;
    notifyListeners();
    await _store.writeBool(AppConstants.keyAdhanEnabled, value: enabled);
  }

  Future<void> setAppearance(AppAppearance appearance) async {
    if (appearance == _appearance) {
      return;
    }
    _appearance = appearance;
    notifyListeners();
    await _store.writeString(AppConstants.keyAppearance, appearance.name);
  }

  Future<void> setAccent(AppAccent accent) async {
    if (accent == _accent) {
      return;
    }
    _accent = accent;
    notifyListeners();
    await _store.writeString(AppConstants.keyAccent, accent.name);
  }

  Future<void> setAmoled({required bool enabled}) async {
    _amoled = enabled;
    notifyListeners();
    await _store.writeBool(AppConstants.keyAmoled, value: enabled);
  }

  Future<void> setMuezzin(Muezzin muezzin) async {
    _muezzin = muezzin;
    notifyListeners();
    await _store.writeString(AppConstants.keyMuezzin, muezzin.id);
  }

  Future<void> setSalawatEnabled({required bool enabled}) async {
    _salawatEnabled = enabled;
    notifyListeners();
    await _store.writeBool(AppConstants.keySalawatEnabled, value: enabled);
  }

  Future<void> setSalawatMinutes(int minutes) async {
    _salawatMinutes = minutes;
    notifyListeners();
    await _store.writeInt(AppConstants.keySalawatMinutes, minutes);
  }

  Future<void> setAsrHanafi({required bool enabled}) async {
    _asrHanafi = enabled;
    notifyListeners();
    await _store.writeBool(AppConstants.keyAsrHanafi, value: enabled);
  }

  Future<void> setHijriOffset(int offset) async {
    _hijriOffset = offset.clamp(-1, 1);
    notifyListeners();
    await _store.writeInt(AppConstants.keyHijriOffset, _hijriOffset);
  }

  /// يحفظ إحداثيات الجهاز؛ ويمسحها عند تعطيل الموقع.
  Future<void> setCoordinates(PrayerCoordinates? value) async {
    _latitude = value?.latitude;
    _longitude = value?.longitude;
    notifyListeners();
    if (value == null) {
      await _store.writeBool(AppConstants.keyHasCoordinates, value: false);
      return;
    }
    await _store.writeDouble(AppConstants.keyLatitude, value.latitude);
    await _store.writeDouble(AppConstants.keyLongitude, value.longitude);
    await _store.writeBool(AppConstants.keyHasCoordinates, value: true);
  }

  Future<void> setUseLocation({required bool enabled}) async {
    _useLocation = enabled;
    notifyListeners();
    await _store.writeBool(AppConstants.keyUseLocation, value: enabled);
  }
}
