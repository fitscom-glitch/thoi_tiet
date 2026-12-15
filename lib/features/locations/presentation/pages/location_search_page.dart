import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/place.dart';
import '../providers/locations_providers.dart';

class LocationSearchPage extends ConsumerStatefulWidget {
  const LocationSearchPage({super.key});

  @override
  ConsumerState<LocationSearchPage> createState() => _LocationSearchPageState();
}

class _LocationSearchPageState extends ConsumerState<LocationSearchPage> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<Place> _results = const [];
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    if (text.trim().length < 2) {
      setState(() => _results = const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(text.trim()));
  }

  Future<void> _search(String query) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final found = await ref.read(geocodingProvider).search(query);
      if (mounted) setState(() => _results = found);
    } catch (_) {
      if (mounted) setState(() => _error = 'Không tìm được địa điểm. Kiểm tra mạng.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _choose(Place? place) async {
    if (place != null) await ref.read(savedPlacesProvider.notifier).add(place);
    await ref.read(selectedPlaceProvider.notifier).select(place);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(savedPlacesProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: _onChanged,
          decoration: const InputDecoration(
            hintText: 'Tìm thành phố, địa điểm...',
            border: InputBorder.none,
          ),
        ),
      ),
      body: ListView(
        children: [
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Padding(padding: const EdgeInsets.all(16), child: Text(_error!)),
          ListTile(
            leading: const Icon(Icons.my_location),
            title: const Text('Vị trí hiện tại (GPS)'),
            onTap: () => _choose(null),
          ),
          for (final p in _results)
            ListTile(
              leading: const Icon(Icons.place_outlined),
              title: Text(p.name),
              subtitle: Text(p.subtitle),
              onTap: () => _choose(p),
            ),
          if (saved.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 4),
              child: Text('ĐÃ LƯU', style: TextStyle(fontSize: 12, letterSpacing: 1)),
            ),
            for (final p in saved)
              ListTile(
                leading: const Icon(Icons.bookmark_outline),
                title: Text(p.name),
                subtitle: Text(p.subtitle),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => ref.read(savedPlacesProvider.notifier).remove(p),
                ),
                onTap: () => _choose(p),
              ),
          ],
        ],
      ),
    );
  }
}
