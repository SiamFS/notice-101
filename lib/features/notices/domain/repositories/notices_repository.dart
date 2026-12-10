import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/notice.dart';

part 'notices_repository.g.dart';

/// Where notices come from and where read state is saved. Every method
/// throws a `Failure` (see failures.dart) and nothing else.
abstract interface class NoticesRepository {
  /// Loads every notice. A notice the phone has saved as unread is unread;
  /// otherwise it is read if the server says so or the phone has saved it
  /// as read.
  Future<NoticeFeed> fetchNotices();

  /// Marks one notice read on the server, then saves it on the phone.
  Future<void> markRead(String id);

  /// Marks one notice unread on the server, then saves it on the phone.
  Future<void> markUnread(String id);

  /// Marks every notice read on the server, then saves [ids] (every loaded
  /// notice) on the phone.
  Future<void> markAllRead(Iterable<String> ids);
}

/// Declared next to the interface so presentation can read it without
/// importing the data layer. `config/dependencies.dart` overrides it with
/// the real implementation; reaching this body means that override is
/// missing.
@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) {
  throw UnimplementedError(
    'noticesRepositoryProvider must be overridden in main.dart',
  );
}
