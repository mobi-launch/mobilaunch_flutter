import 'package:material_ui/material_ui.dart';

import '../../features/auth/tools/auth_wrapper.dart';
import '../../features/auth/view/sign_up_screen.dart';
import '../../features/onboarding/onboarding.dart';
import '../../features/settings/settings_page.dart';
import 'camera_screen.dart';
import 'garden_screen.dart';

/// An example that uses the whole kit: onboarding, accounts, the camera, AI,
/// storage and payments. It needs Firebase.
class PlantRecognizerApp extends StatefulWidget {
  const PlantRecognizerApp({super.key});

  @override
  State<PlantRecognizerApp> createState() => _PlantRecognizerAppState();
}

class _PlantRecognizerAppState extends State<PlantRecognizerApp> {
  static const _tabs = [CameraScreen(), GardenScreen(), SettingsPage()];

  /// Save this with shared_preferences to show the onboarding only once.
  bool _hasSeenOnboarding = false;
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return AuthWrapper(
      signedOutBuilder: (context) => _hasSeenOnboarding
          ? const SignUpScreen()
          : SimpleOnboarding(
              onFinish: () => setState(() => _hasSeenOnboarding = true),
            ),
      signedInBuilder: (context) => Scaffold(
        body: _tabs[_index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.camera_alt_outlined),
              label: 'Scan',
            ),
            NavigationDestination(
              icon: Icon(Icons.local_florist_outlined),
              label: 'My garden',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
