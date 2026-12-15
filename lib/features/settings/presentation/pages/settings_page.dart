import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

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
          const _BackgroundLocationTile(),
          const SizedBox(height: 16),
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

/// Trạng thái quyền vị trí nền: cần "Luôn cho phép" để widget lấy GPS khi không mở app.
class _BackgroundLocationTile extends StatefulWidget {
  const _BackgroundLocationTile();

  @override
  State<_BackgroundLocationTile> createState() => _BackgroundLocationTileState();
}

class _BackgroundLocationTileState extends State<_BackgroundLocationTile>
    with WidgetsBindingObserver {
  LocationPermission? _permission;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Quay lại từ màn hình cài đặt hệ thống thì đọc lại quyền.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    final p = await Geolocator.checkPermission();
    if (mounted) setState(() => _permission = p);
  }

  Future<void> _request() async {
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    // "Luôn cho phép" chỉ chọn được trong cài đặt hệ thống (Android 11+).
    if (p == LocationPermission.whileInUse || p == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
    }
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final always = _permission == LocationPermission.always;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(always ? Icons.location_on : Icons.location_off),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    always ? 'Vị trí nền cho widget: đã bật' : 'Vị trí nền cho widget: chưa bật',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              always
                  ? 'Widget tự lấy vị trí GPS mới khi cập nhật hoặc khi bấm nút làm mới. '
                      'Nếu bạn đã chọn một thành phố cố định thì widget giữ thành phố đó.'
                  : 'Để widget theo vị trí GPS khi bạn không mở ứng dụng, hãy chọn '
                      '"Luôn cho phép" (Quyền → Vị trí → Luôn cho phép).',
            ),
            if (!always) ...[
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: _request,
                child: const Text('Cho phép luôn'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
