import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.tr('app.title'),
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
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
