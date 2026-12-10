import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/notices/presentation/widgets/notices_screen.dart';

part 'router.g.dart';

/// The app has one screen, so one route. Going through go_router anyway
/// keeps deep links easy to add later.
///
/// A provider rather than a global, so each app start and each test gets
/// its own router, disposed with its container.
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const NoticesScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
