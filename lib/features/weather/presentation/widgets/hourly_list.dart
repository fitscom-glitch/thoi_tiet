import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_formatters.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/utils/weather_code.dart';
import '../../../../l10n/strings.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/weather.dart';
import 'glass_card.dart';

class HourlyList extends ConsumerWidget {
  const HourlyList({super.key, required this.hours});

  final List<HourlyForecast> hours;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(unitProvider);

    return GlassCard(
      title: S.hourly,
      icon: Icons.schedule,
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
      child: SizedBox(
        height: 112,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: hours.length,
          itemBuilder: (context, i) {
            final h = hours[i];
            return SizedBox(
              width: 62,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(i == 0 ? 'Bây giờ' : Fmt.hourShort(h.time),
                      style: const TextStyle(fontSize: 13, color: Colors.white70)),
                  Icon(WeatherCode.iconFor(h.kind, h.isDay), color: Colors.white, size: 24),
                  SizedBox(
                    height: 14,
                    child: h.precipProbability >= 10
                        ? Text('${h.precipProbability.round()}%',
                            style: const TextStyle(fontSize: 11, color: Color(0xFF9AD8FF)))
                        : null,
                  ),
                  Text(UnitConverter.short(h.tempC, unit),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
