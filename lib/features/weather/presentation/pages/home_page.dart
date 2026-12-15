import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/weather_code.dart';
import '../../../../l10n/strings.dart';
import '../animated_background/weather_background.dart';
import '../providers/weather_providers.dart';
import '../widgets/current_header.dart';
import '../widgets/daily_list.dart';
import '../widgets/detail_grid.dart';
import '../widgets/hourly_list.dart';
import '../../domain/entities/weather.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(weatherProvider);
    final weather = async.valueOrNull;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: WeatherBackground(
              kind: weather?.current.kind ?? WeatherKind.clear,
              isDay: weather?.current.isDay ?? true,
            ),
          ),
          SafeArea(
            child: async.when(
              data: (w) => _HomeContent(weather: w),
              loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
              error: (e, _) => _ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(weatherProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.weather});

  final Weather weather;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () => ref.refresh(weatherProvider.future),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.search),
                tooltip: 'Tìm địa điểm',
                onPressed: () => context.push('/search'),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                tooltip: 'Cài đặt',
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),
          CurrentHeader(weather: weather),
          const SizedBox(height: 24),
          HourlyList(hours: weather.nextHours),
          const SizedBox(height: 14),
          DailyList(weather: weather),
          const SizedBox(height: 14),
          DetailGrid.today(weather),
          const SizedBox(height: 16),
          const Center(
            child: Text(S.dataSource, style: TextStyle(fontSize: 11, color: Colors.white54)),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: Colors.white70),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text(S.retry)),
          ],
        ),
      ),
    );
  }
}
