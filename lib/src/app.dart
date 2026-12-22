import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_shop/src/routing/app_router.dart';
import 'package:mini_shop/src/shared/widgets/ui/app/app_platform.dart';
import 'package:mini_shop/src/theme/theme.dart';
import 'package:mini_shop/src/theme/theme_mode_provider.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    final current = MaterialApp.router(
      title: 'Mini Shop',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(primaryColorHex: '#6750A4'),
      darkTheme: buildDarkTheme(primaryColorHex: '#6750A4'),
      themeMode: themeMode,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      routerConfig: appRouter,
    );

    return AppPlatformScope(
      style: AppPlatformStyle.adaptive,
      child: current,
    );
  }
}
