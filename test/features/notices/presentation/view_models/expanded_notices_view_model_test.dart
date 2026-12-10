import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/presentation/view_models/expanded_notices_view_model.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer.test();
    container.listen(expandedNoticesViewModelProvider, (_, _) {});
  });

  void toggle(String id) =>
      container.read(expandedNoticesViewModelProvider.notifier).toggle(id);

  bool isExpanded(String id) => container.read(isNoticeExpandedProvider(id));

  test('nothing is expanded at first', () {
    expect(isExpanded('a'), isFalse);
  });

  test('toggle opens a notice, and toggling again closes it', () {
    toggle('a');
    expect(isExpanded('a'), isTrue);
    toggle('a');
    expect(isExpanded('a'), isFalse);
  });

  test('several notices can be open at once', () {
    toggle('a');
    toggle('b');
    expect(isExpanded('a'), isTrue);
    expect(isExpanded('b'), isTrue);
    expect(isExpanded('c'), isFalse);
  });
}
