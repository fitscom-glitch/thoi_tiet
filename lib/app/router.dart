import 'package:go_router/go_router.dart';

import '../features/locations/presentation/pages/location_search_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';
import '../features/weather/presentation/pages/daily_detail_page.dart';
import '../features/weather/presentation/pages/home_page.dart';

final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePage(),
      routes: [
        GoRoute(
          path: 'search',
          builder: (context, state) => const LocationSearchPage(),
        ),
        GoRoute(
          path: 'settings',
          builder: (context, state) => const SettingsPage(),
        ),
        GoRoute(
          path: 'day/:index',
          builder: (context, state) => DailyDetailPage(
            index: int.tryParse(state.pathParameters['index'] ?? '') ?? 0,
          ),
        ),
      ],
    ),
  ],
);
