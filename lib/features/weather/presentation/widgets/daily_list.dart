import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/date_formatters.dart';
import '../../../../core/utils/unit_converter.dart';
import '../../../../core/utils/weather_code.dart';
import '../../../../l10n/strings.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/weather.dart';
import 'glass_card.dart';

class DailyList extends ConsumerWidget {
  const DailyList({super.key, required this.weather});

  final Weather weather;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(unitProvider);
    final days = weather.daily;

    return GlassCard(
      title: S.daily,
      icon: Icons.calendar_month,
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 4),
      child: Column(
        children: [
          for (var i = 0; i < days.length; i++)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.push('/day/$i'),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(Fmt.dayLabel(days[i].date, weather.today.date),
                          style: const TextStyle(fontSize: 15)),
                    ),
                    Icon(WeatherCode.iconFor(days[i].kind, true), size: 22),
                    SizedBox(
                      width: 48,
                      child: Text(
                        days[i].precipProbMax >= 10 ? '${days[i].precipProbMax.round()}%' : '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF9AD8FF)),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        '${UnitConverter.short(days[i].minC, unit)}  /  '
                        '${UnitConverter.short(days[i].maxC, unit)}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 18, color: Colors.white54),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
