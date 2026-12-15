import 'package:flutter/material.dart';

import '../../../../core/utils/date_formatters.dart';
import '../../../../l10n/strings.dart';
import '../../domain/entities/weather.dart';
import 'glass_card.dart';

class DetailTile {
  const DetailTile(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;
}

/// Lưới 2 cột các chỉ số chi tiết.
class DetailGrid extends StatelessWidget {
  const DetailGrid({super.key, required this.tiles, this.title = S.details});

  final List<DetailTile> tiles;
  final String title;

  factory DetailGrid.today(Weather w) {
    final c = w.current;
    final d = w.today;
    return DetailGrid(tiles: [
      DetailTile(Icons.water_drop_outlined, S.humidity, '${c.humidity.round()}%'),
      DetailTile(Icons.air, S.wind, '${c.windKmh.round()} km/h ${Fmt.windDirection(c.windDirection)}'),
      DetailTile(Icons.speed, S.pressure, '${c.pressure.round()} hPa'),
      DetailTile(Icons.wb_sunny_outlined, S.uv, d.uvMax.toStringAsFixed(1)),
      DetailTile(Icons.wb_twilight, S.sunrise, Fmt.hour(d.sunrise)),
      DetailTile(Icons.nights_stay_outlined, S.sunset, Fmt.hour(d.sunset)),
      DetailTile(Icons.umbrella_outlined, S.rainfall, '${d.precipSum.toStringAsFixed(1)} mm'),
      DetailTile(Icons.cloud_outlined, S.clouds, '${c.cloudCover.round()}%'),
    ]);
  }

  factory DetailGrid.day(DailyForecast d) => DetailGrid(tiles: [
        DetailTile(Icons.umbrella_outlined, 'Khả năng mưa', '${d.precipProbMax.round()}%'),
        DetailTile(Icons.water_drop_outlined, S.rainfall, '${d.precipSum.toStringAsFixed(1)} mm'),
        DetailTile(Icons.wb_sunny_outlined, S.uv, d.uvMax.toStringAsFixed(1)),
        DetailTile(Icons.wb_twilight, S.sunrise, Fmt.hour(d.sunrise)),
        DetailTile(Icons.nights_stay_outlined, S.sunset, Fmt.hour(d.sunset)),
      ]);

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      title: title,
      icon: Icons.tune,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = (constraints.maxWidth - 12) / 2;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final t in tiles)
                SizedBox(
                  width: w,
                  child: Row(
                    children: [
                      Icon(t.icon, size: 22, color: Colors.white70),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.label,
                                style: const TextStyle(fontSize: 12, color: Colors.white70)),
                            Text(t.value,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
