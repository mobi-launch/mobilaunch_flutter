import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'config/app_config.dart';
import 'config/app_theme.dart';
import 'features/start/start_screen.dart';
import 'firebase_options.dart';
import 'services/firebase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicenses);

  await dotenv.load(isOptional: true);
  await startFirebase(DefaultFirebaseOptions.currentPlatform);

  runApp(const ProviderScope(child: MobiLaunchApp()));
}

class MobiLaunchApp extends StatelessWidget {
  const MobiLaunchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // The first screen. Replace it with your own.
      home: const StartScreen(),
    );
  }
}

/// The fonts are free to use as long as their licenses come with the app.
Stream<LicenseEntry> _fontLicenses() async* {
  for (final font in ['familjen_grotesk', 'inter']) {
    final license = await rootBundle.loadString('assets/fonts/$font/OFL.txt');
    yield LicenseEntryWithLineBreaks([font], license);
  }
}
