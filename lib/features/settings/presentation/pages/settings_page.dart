import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/unit_converter.dart';
import '../../../weather/presentation/providers/weather_providers.dart';
import '../providers/settings_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unit = ref.watch(unitProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Đơn vị nhiệt độ chính trong ứng dụng'),
          const SizedBox(height: 8),
          SegmentedButton<TemperatureUnit>(
            segments: const [
              ButtonSegment(value: TemperatureUnit.celsius, label: Text('°C')),
              ButtonSegment(value: TemperatureUnit.fahrenheit, label: Text('°F')),
            ],
            selected: {unit},
            onSelectionChanged: (s) => ref.read(unitProvider.notifier).set(s.first),
          ),
          const SizedBox(height: 24),
          const Text(
            'Widget ngoài màn hình chính luôn hiển thị đồng thời °C và °F, '
            'không phụ thuộc cài đặt này.\n\n'
            'Cách thêm widget: nhấn giữ màn hình chính → Widget → Thời tiết.',
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              ref.invalidate(weatherProvider);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đang làm mới dữ liệu và widget...')),
              );
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Làm mới dữ liệu & widget ngay'),
          ),
        ],
      ),
    );
  }
}
