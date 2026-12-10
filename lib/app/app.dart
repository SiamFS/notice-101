import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../routing/router.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.tr('app.title'),
      // Debug builds are what reviewers run and screenshot, so they should
      // look like the real app.
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: ref.watch(routerProvider),
      // easy_localization's own list ends with the legacy in-SDK Material
      // delegates, which material_ui widgets can't read (Flutter 3.50
      // moved Material into package:material_ui). Keep only its translation
      // delegate (always first) and add material_ui's delegates, which also
      // include the Cupertino and Widgets ones.
      localizationsDelegates: [
        context.localizationDelegates.first,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: context.supportedLocales,
      locale: context.locale,
    );
  }
}
