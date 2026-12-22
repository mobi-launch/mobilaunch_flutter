import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../config/app_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/revenuecat_provider.dart';
import '../../providers/user_provider.dart';
import '../auth/view/delete_account_screen.dart';
import '../payments/payments.dart';
import '../reviews/review_asker.dart';
import 'edit_name_screen.dart';
import 'legal_page.dart';

/// Settings with what the stores expect: restore purchases, delete the account,
/// and the legal texts.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPro = ref.watch(revenueCatProvider).isProUser;
    final user = ref.watch(authProvider).value;
    final name = ref.watch(userProvider).value?.displayName;

    void open(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppConfig.spacingM),
        children: [
          _Tile(
            Icons.workspace_premium_outlined,
            isPro ? 'You have Pro' : 'Upgrade to Pro',
            isPro ? null : () => showPaywall(context, ref),
          ),
          _Tile(
            Icons.restore,
            'Restore purchases',
            () => restorePurchases(context, ref),
          ),
          if (user != null) ...[
            const Divider(),
            _Tile(
              Icons.person_outline,
              'Change your name',
              () => open(EditNameScreen(currentName: name)),
            ),
            _Tile(
              Icons.logout,
              'Sign out',
              () => ref.read(authProvider.notifier).signOut(),
            ),
            _Tile(
              Icons.delete_outline,
              'Delete your account',
              () => open(const DeleteAccountScreen()),
            ),
          ],
          const Divider(),
          // iOS can't open the store page without the id.
          if (AppConfig.appStoreId.isNotEmpty)
            const _Tile(
              Icons.star_outline,
              'Rate the app',
              ReviewAsker.openStoreListing,
            ),
          _Tile(Icons.share_outlined, 'Share the app', () => _share(context)),
          _Tile(
            Icons.privacy_tip_outlined,
            'Privacy policy',
            () => open(const LegalPage.privacy()),
          ),
          _Tile(
            Icons.article_outlined,
            'Terms of service',
            () => open(const LegalPage.terms()),
          ),
          _Tile(
            Icons.info_outline,
            'About',
            () => showAboutDialog(
              context: context,
              applicationName: AppConfig.appName,
              applicationLegalese: AppConfig.companyName,
            ),
          ),
        ],
      ),
    );
  }

  void _share(BuildContext context) {
    final box = context.findRenderObject()! as RenderBox;
    SharePlus.instance.share(
      ShareParams(
        text: 'Have a look at ${AppConfig.appName}: ${AppConfig.shareUrl}',
        // An iPad shows the menu next to this place, and fails without it.
        sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      ListTile(leading: Icon(icon), title: Text(label), onTap: onTap);
}
