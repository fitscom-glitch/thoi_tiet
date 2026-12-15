import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/date_formatters.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/utils/weather_code.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../animated_background/weather_background.dart';
import '../providers/weather_providers.dart';
import '../widgets/detail_grid.dart';
import '../widgets/glass_card.dart';

/// Chi tiết một ngày: tổng quan + dự báo từng giờ trong ngày.
class DailyDetailPage extends ConsumerWidget {
  const DailyDetailPage({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherProvider).valueOrNull;
    if (weather == null || index < 0 || index >= weather.daily.length) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Không có dữ liệu')),
      );
    }

    final unit = ref.watch(unitProvider);
    final day = weather.daily[index];
    final hours = weather.hoursOf(day.date);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: WeatherBackground(kind: day.kind, isDay: true)),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => context.pop(),
                  ),
                ),
                Center(
                  child: Column(
                    children: [
                      Text(
                        '${Fmt.weekday(day.date)}, ${Fmt.dayDate(day.date)}',
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w600, shadows: kTextShadow),
                      ),
                      const SizedBox(height: 6),
                      Icon(WeatherCode.iconFor(day.kind, true), size: 56),
                      Text(WeatherCode.describe(day.code),
                          style: const TextStyle(fontSize: 18, shadows: kTextShadow)),
                      const SizedBox(height: 6),
                      // Cả hai đơn vị cùng lúc
                      Text(
                        '${UnitConverter.celsius(day.minC)} – ${UnitConverter.celsius(day.maxC)}',
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w300),
                      ),
                      Text(
                        '${UnitConverter.fahrenheit(day.minC)} – ${UnitConverter.fahrenheit(day.maxC)}',
                        style: const TextStyle(fontSize: 18, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                DetailGrid.day(day),
                const SizedBox(height: 14),
                GlassCard(
                  title: 'THEO GIỜ',
                  icon: Icons.schedule,
                  child: Column(
                    children: [
                      for (final h in hours)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              SizedBox(width: 56, child: Text(Fmt.hour(h.time))),
                              Icon(WeatherCode.iconFor(h.kind, h.isDay), size: 20),
                              SizedBox(
                                width: 52,
                                child: Text(
                                  h.precipProbability >= 10
                                      ? '${h.precipProbability.round()}%'
                                      : '',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontSize: 12, color: Color(0xFF9AD8FF)),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  '${h.windKmh.round()} km/h',
                                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                                ),
                              ),
                              Text(
                                '${UnitConverter.short(h.tempC, unit)}  '
                                '(${UnitConverter.short(h.tempC, unit.other)}${unit.other == TemperatureUnit.celsius ? 'C' : 'F'})',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
