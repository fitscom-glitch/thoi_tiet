import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/place.dart';

class PlaceLocalDataSource {
  PlaceLocalDataSource(this._prefs);

  final SharedPreferences _prefs;

  static const _savedKey = 'saved_places';
  static const _selectedKey = 'selected_place';
  static const _lastKey = 'last_place';

  List<Place> readSaved() {
    final raw = _prefs.getStringList(_savedKey) ?? const [];
    return raw
        .map((s) => Place.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<void> writeSaved(List<Place> places) => _prefs.setStringList(
        _savedKey,
        places.map((p) => jsonEncode(p.toJson())).toList(),
      );

  /// null nghĩa là dùng GPS.
  Place? readSelected() => _read(_selectedKey);

  Future<void> writeSelected(Place? place) => place == null
      ? _prefs.remove(_selectedKey)
      : _prefs.setString(_selectedKey, jsonEncode(place.toJson()));

  /// Địa điểm gần nhất đã tải thời tiết (dùng cho tác vụ nền).
  Place? readLastPlace() => _read(_lastKey);

  Future<void> writeLastPlace(Place place) =>
      _prefs.setString(_lastKey, jsonEncode(place.toJson()));

  Place? _read(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return Place.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
