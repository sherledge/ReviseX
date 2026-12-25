import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/database.dart';
import 'screens/onboarding.dart';
import 'screens/shell.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['DM Sans', 'Anonymous Pro'], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  final store = Store(AppDatabase());
  await store.load();
  runApp(ProviderScope(overrides: [storeProvider.overrideWith((_) => store)], child: const ReviseXApp()));
}

class ReviseXApp extends ConsumerWidget {
  const ReviseXApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(storeProvider.select((s) => s.theme));
    final onboarded = ref.watch(storeProvider.select((s) => s.onboarded));
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ReviseX',
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.values.asNameMap()[theme] ?? ThemeMode.system,
      home: onboarded ? const Shell() : const Onboarding(),
    );
  }
}
