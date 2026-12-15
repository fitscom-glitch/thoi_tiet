import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../../core/services/location_service.dart';
import '../../data/geocoding_remote_datasource.dart';
import '../../data/place_local_datasource.dart';
import '../../domain/entities/place.dart';

final geocodingProvider =
    Provider((ref) => GeocodingRemoteDataSource(ref.watch(dioProvider)));

final placeStoreProvider =
    Provider((ref) => PlaceLocalDataSource(ref.watch(sharedPrefsProvider)));

final locationServiceProvider = Provider(
  (ref) => LocationService(ref.watch(geocodingProvider), ref.watch(placeStoreProvider)),
);

/// Địa điểm đang chọn. null = dùng vị trí GPS hiện tại.
class SelectedPlaceNotifier extends Notifier<Place?> {
  @override
  Place? build() => ref.watch(placeStoreProvider).readSelected();

  Future<void> select(Place? place) async {
    state = place;
    await ref.read(placeStoreProvider).writeSelected(place);
  }
}

final selectedPlaceProvider =
    NotifierProvider<SelectedPlaceNotifier, Place?>(SelectedPlaceNotifier.new);

class SavedPlacesNotifier extends Notifier<List<Place>> {
  @override
  List<Place> build() => ref.watch(placeStoreProvider).readSaved();

  Future<void> add(Place place) async {
    if (state.contains(place)) return;
    state = [...state, place];
    await ref.read(placeStoreProvider).writeSaved(state);
  }

  Future<void> remove(Place place) async {
    state = state.where((p) => p != place).toList();
    await ref.read(placeStoreProvider).writeSaved(state);
  }
}

final savedPlacesProvider =
    NotifierProvider<SavedPlacesNotifier, List<Place>>(SavedPlacesNotifier.new);
