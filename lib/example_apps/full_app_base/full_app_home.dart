import 'package:material_ui/material_ui.dart';

import '../../features/settings/settings_page.dart';

/// An empty app with three tabs, to start your own from.
class FullAppHome extends StatefulWidget {
  const FullAppHome({super.key});

  @override
  State<FullAppHome> createState() => _FullAppHomeState();
}

class _FullAppHomeState extends State<FullAppHome> {
  static const _pages = [
    Center(child: Text('Put your first page here.')),
    Center(child: Text('Put your second page here.')),
    SettingsPage(),
  ];

  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
