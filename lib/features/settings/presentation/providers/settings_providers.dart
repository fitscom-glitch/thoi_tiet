import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../../core/utils/unit_converter.dart';

/// Đơn vị nhiệt độ chính trong app. Widget luôn hiển thị cả °C và °F.
class UnitNotifier extends Notifier<TemperatureUnit> {
  static const _key = 'temp_unit';

  @override
  TemperatureUnit build() => ref.watch(sharedPrefsProvider).getString(_key) == 'f'
      ? TemperatureUnit.fahrenheit
      : TemperatureUnit.celsius;

  void set(TemperatureUnit unit) {
    state = unit;
    ref
        .read(sharedPrefsProvider)
        .setString(_key, unit == TemperatureUnit.fahrenheit ? 'f' : 'c');
  }

  void toggle() => set(state.other);
}

final unitProvider = NotifierProvider<UnitNotifier, TemperatureUnit>(UnitNotifier.new);
