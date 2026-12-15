import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/unit_converter.dart';
import '../../../../core/utils/weather_code.dart';
import '../../../../l10n/strings.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/weather.dart';
import 'glass_card.dart';

/// Hiển thị đồng thời °C và °F; chạm vào nhiệt độ để hoán đổi đơn vị chính.
class CurrentHeader extends ConsumerWidget {
  const CurrentHeader({super.key, required this.weather});

  final Weather weather;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(unitProvider);
    final c = weather.current;
    final today = weather.today;
    final primary = UnitConverter.format(c.tempC, unit);
    final secondary = UnitConverter.format(c.tempC, unit.other);

    return Column(
      children: [
        Text(
          weather.place.name,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            shadows: kTextShadow,
          ),
        ),
        if (weather.place.subtitle.isNotEmpty)
          Text(
            weather.place.subtitle,
            style: const TextStyle(fontSize: 13, color: Colors.white70, shadows: kTextShadow),
          ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => ref.read(unitProvider.notifier).toggle(),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  primary,
                  style: const TextStyle(
                    fontSize: 84,
                    fontWeight: FontWeight.w200,
                    color: Colors.white,
                    height: 1.1,
                    shadows: kTextShadow,
                  ),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Text(
                    secondary,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w300,
                      color: Colors.white70,
                      shadows: kTextShadow,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(WeatherCode.iconFor(c.kind, c.isDay), color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              WeatherCode.describe(c.code),
              style: const TextStyle(fontSize: 18, color: Colors.white, shadows: kTextShadow),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${S.high} ${UnitConverter.short(today.maxC, unit)}   '
          '${S.low} ${UnitConverter.short(today.minC, unit)}   ·   '
          '${S.feelsLike} ${UnitConverter.short(c.feelsLikeC, unit)}',
          style: const TextStyle(fontSize: 14, color: Colors.white70, shadows: kTextShadow),
        ),
        const SizedBox(height: 4),
        const GlassHint(),
      ],
    );
  }
}

class GlassHint extends StatelessWidget {
  const GlassHint({super.key});

  @override
  Widget build(BuildContext context) => const Text(
        'Chạm vào nhiệt độ để đổi °C / °F',
        style: TextStyle(fontSize: 11, color: Colors.white54),
      );
}
