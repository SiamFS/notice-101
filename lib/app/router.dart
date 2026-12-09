import 'package:go_router/go_router.dart';

import '../features/notices/presentation/screens/notices_screen.dart';

/// The app has one screen, so one route. go_router is kept because the brief
/// asks for it, and it makes deep links easy to add later.
final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const NoticesScreen()),
  ],
);
