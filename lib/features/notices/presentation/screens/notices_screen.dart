import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_locales.dart';

/// The single screen of the app. For now it only shows the header and the
/// language toggle; the list and its states arrive in feature/notices-ui.
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isBangla = context.locale == AppLocales.bangla;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('notices.title')),
        actions: [
          Tooltip(
            message: context.tr('language.tooltip'),
            child: TextButton(
              onPressed: () => context.setLocale(
                isBangla ? AppLocales.english : AppLocales.bangla,
              ),
              child: Text(context.tr('language.switchTo')),
            ),
          ),
        ],
      ),
    );
  }
}
